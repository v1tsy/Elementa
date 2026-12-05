// Hide the extra console window in release builds on Windows.
#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

use std::fs;
use std::path::PathBuf;

use tauri::plugin::{Builder as PluginBuilder, TauriPlugin};
use tauri::{WebviewUrl, WebviewWindowBuilder, Wry};

/// Folder created next to the executable for all of the app's user data.
const DATA_DIR_NAME: &str = "Elementa-Data";

/// Injects shim.js (credits links -> system browser) into every page load.
fn link_shim() -> TauriPlugin<Wry> {
    PluginBuilder::<Wry>::new("ptshim")
        .js_init_script(include_str!("shim.js").to_string())
        .build()
}

/// Portable mode: `<folder of the exe>/Elementa-Data/webview`.
/// Returns None if the folder cannot be created or written to
/// (for example when the exe sits in a protected folder or on a read-only drive).
fn portable_webview_dir() -> Option<PathBuf> {
    let exe = std::env::current_exe().ok()?;
    let base = exe.parent()?.join(DATA_DIR_NAME);
    let web = base.join("webview");
    fs::create_dir_all(&web).ok()?;
    let probe = base.join(".write-test");
    fs::write(&probe, b"ok").ok()?;
    fs::remove_file(&probe).ok()?;
    Some(web)
}

/// Creates the main window. With `Some(dir)` the web view stores its data in `dir`
/// (portable mode); with `None` it uses the default per-user Windows location
/// (%LOCALAPPDATA%\io.github.v1tsy.elementa).
fn build_window(app: &tauri::App, data_dir: Option<PathBuf>) -> tauri::Result<tauri::WebviewWindow> {
    let mode = if data_dir.is_some() { "portable" } else { "appdata" };
    let script = format!(
        "window.__ELEMENTA_STORAGE__ = {{ mode: \"{}\" }};\n{}",
        mode,
        include_str!("notice.js")
    );

    let mut builder = WebviewWindowBuilder::new(app, "main", WebviewUrl::App("index.html".into()))
        .title("Periodic Table")
        .inner_size(1280.0, 820.0)
        .min_inner_size(900.0, 600.0)
        .resizable(true)
        .center()
        .initialization_script(&script);

    if let Some(dir) = data_dir {
        builder = builder.data_directory(dir);
    }
    builder.build()
}

fn main() {
    tauri::Builder::default()
        .plugin(tauri_plugin_opener::init())
        .plugin(link_shim())
        .setup(|app| {
            let portable = portable_webview_dir();
            match build_window(app, portable.clone()) {
                Ok(_) => Ok(()),
                // Portable folder looked writable but the web view still failed:
                // retry once with the default AppData location.
                Err(_) if portable.is_some() => {
                    build_window(app, None)?;
                    Ok(())
                }
                Err(e) => Err(e.into()),
            }
        })
        .run(tauri::generate_context!())
        .expect("error while running Periodic Table");
}
