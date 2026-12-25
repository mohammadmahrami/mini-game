// Lightweight localStorage bridge for persisting player names and match target on Web.
(function () {
  var PREFIX = 'takhteh_jamshid_';
  window.takhtehPrefsGet = function (key) {
    try {
      return window.localStorage.getItem(PREFIX + key);
    } catch (_) {
      return null;
    }
  };
  window.takhtehPrefsSet = function (key, value) {
    try {
      window.localStorage.setItem(PREFIX + key, value);
    } catch (_) {}
  };
})();
