// Boot for the deployed symptom-lab build.
// Flutter's own flutter.js defines window._flutter.loader; this file only says
// which bundle to run and which CanvasKit variant to use. The "full" variant is
// required: the default chromium variant does not match this build.
(function poll() {
  if (window._flutter && window._flutter.loader) {
    window._flutter.loader
      .loadEntrypoint({ entrypointUrl: 'main.dart.js' })
      .then(function (init) { return init.initializeEngine({ canvasKitVariant: 'full' }); })
      .then(function (app) { return app.runApp(); })
      .catch(function (e) { console.error('boot failed', e); });
  } else {
    setTimeout(poll, 100);
  }
})();
