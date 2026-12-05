// Stage 0 shim. Runs before the page's own scripts.
// The page's credits links use target=_blank, which a Tauri webview ignores.
// Route exactly those clicks to the system browser through the opener plugin.
// Only the two URLs allowed in capabilities/default.json will actually open.
(function () {
  document.addEventListener(
    "click",
    function (ev) {
      var a = ev.target && ev.target.closest ? ev.target.closest("a[href]") : null;
      if (!a) return;
      var url = a.href;
      if (!/^https:\/\//i.test(url)) return;
      ev.preventDefault();
      try {
        window.__TAURI_INTERNALS__.invoke("plugin:opener|open_url", { url: url });
      } catch (e) {}
    },
    true
  );
})();
