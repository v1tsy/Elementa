// Runs before the page's own scripts. If the app had to fall back to the Windows
// AppData folder (it could not write next to the executable), tell the user once
// the page has loaded, using the page's own toast + language helper.
(function () {
  var info = window.__ELEMENTA_STORAGE__ || {};
  if (info.mode !== "appdata") return;
  function show() {
    try {
      toast(
        g(
          "The app can't write next to its own folder, so your data is stored in your Windows AppData folder instead.",
          "برنامه نتوانست داده‌ها را کنار خود ذخیره کند؛ داده‌های شما در پوشه AppData ویندوز نگه‌داری می‌شود."
        )
      );
    } catch (e) {}
  }
  window.addEventListener("load", function () {
    setTimeout(show, 1500);
  });
})();
