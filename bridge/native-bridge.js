/**
 * PinWraith same-origin native bridge (example).
 *
 * This file is NOT in the live PWA yet. Adding it later requires a pull request
 * on majalen3/arsenal-pro-bowling that:
 *   - copies this file to js/native-bridge.js
 *   - adds <script src="js/native-bridge.js"></script> (classic, CSP-safe)
 *   - lists the file in the service worker precache and bumps the cache name
 *
 * It talks to the iOS wrapper only through window.webkit.messageHandlers.pinwraith,
 * which the wrapper registers in native code. No third-party script is loaded.
 * If the handler is missing (browser, TWA, or home-screen PWA), every function
 * is a silent no-op so the web app is unchanged.
 */
(function (global) {
  "use strict";

  var handler =
    global.webkit &&
    global.webkit.messageHandlers &&
    global.webkit.messageHandlers.pinwraith
      ? global.webkit.messageHandlers.pinwraith
      : null;

  var seq = 0;
  function callNative(payload) {
    if (!handler) {
      return Promise.resolve({ ok: false, skipped: true });
    }
    return new Promise(function (resolve) {
      seq += 1;
      var cb = "pinwraith_" + String(seq);
      payload.callback = cb;
      global[cb] = function (result) {
        try {
          delete global[cb];
        } catch (e) {}
        resolve(result || { ok: true });
      };
      try {
        handler.postMessage(payload);
      } catch (err) {
        delete global[cb];
        resolve({ ok: false, error: "post_failed" });
      }
    });
  }

  var api = {
    isNative: !!handler,
    haptic: function (kind) {
      return callNative({ type: "haptic", kind: kind || "confirm" });
    },
    pollImport: function () {
      return callNative({ type: "pollImport" });
    },
    readImport: function (name) {
      return callNative({ type: "readImport", name: name }).then(function (result) {
        if (!result || !result.ok || !result.base64) return result;
        var binary = global.atob(result.base64);
        var bytes = new Uint8Array(binary.length);
        for (var i = 0; i < binary.length; i += 1) bytes[i] = binary.charCodeAt(i);
        result.blob = new Blob([bytes], { type: result.mime || "application/octet-stream" });
        delete result.base64;
        return result;
      });
    }
  };

  global.PinWraithNative = api;
})(window);
