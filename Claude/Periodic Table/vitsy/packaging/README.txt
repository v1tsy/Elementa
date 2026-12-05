Periodic Table (Elementa) - portable, English / Persian
====================================================
  The program file is Elementa.exe; its data folder is Elementa-Data.

HOW TO RUN
  1. Extract the whole ZIP to any folder (Desktop, a USB drive, D:\Apps ...).
  2. Double-click Elementa.exe. There is nothing to install.

REQUIREMENTS
  Windows 10 or 11, 64-bit, with the Microsoft WebView2 Runtime.
  Windows 11 includes it. Most Windows 10 PCs already have it. If the app does not
  start, install the "Evergreen Bootstrapper" (about 2 MB) from Microsoft:
  https://developer.microsoft.com/microsoft-edge/webview2/

WHERE YOUR DATA IS STORED
  The app keeps your settings, profiles, XP, achievements, quiz history and review
  cards in a folder called "Elementa-Data" right next to Elementa.exe.
  - Move or copy the WHOLE Elementa folder (with Elementa-Data inside) and your
    progress goes with it. Close the app first.
  - Copy ONLY Elementa.exe somewhere else and that copy starts completely fresh.
  - Delete Elementa-Data and the app starts fresh.

IF ELEMENTA CANNOT WRITE NEXT TO THE APP
  If the folder is read-only or protected (for example C:\Program Files), the app
  stores its data in your Windows AppData folder instead:
      %LOCALAPPDATA%\io.github.v1tsy.elementa
  The app shows a message at start-up when this happens.

BACKUPS
  Use Export progress in the app to save a copy of your progress. Keep it
  private - it contains your profile and history.

FIRST START ON WINDOWS
  Because the app is not code-signed yet, Windows SmartScreen may say "Windows
  protected your PC". Choose More info, then Run anyway. Compare the file's
  SHA-256 with SHA256SUMS.txt from the release page if you want to be sure.

LICENSE
  MIT (see LICENSE). Third-party notices: THIRD_PARTY_NOTICES.md and
  THIRD_PARTY_LICENSES.html.
  Credits: github.com/v1tsy  -  t.me/aevlune
