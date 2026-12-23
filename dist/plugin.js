var capacitorAirPlay = (function (exports, core) {
    'use strict';

    const AirPlay = core.registerPlugin('AirPlay', {
        web: () => Promise.resolve().then(function () { return web; }).then((m) => new m.AirPlayWeb()),
    });

    const WEB_UNAVAILABLE_ERROR = 'AirPlay is not available on Web. AirPlay is only available on iOS.';
    class AirPlayWeb extends core.WebPlugin {
        async show() {
            throw new Error(WEB_UNAVAILABLE_ERROR);
        }
        async hide() {
            // Nothing to hide on web.
        }
        async isAvailable() {
            return { available: false };
        }
    }

    var web = /*#__PURE__*/Object.freeze({
        __proto__: null,
        AirPlayWeb: AirPlayWeb
    });

    exports.AirPlay = AirPlay;

    return exports;

})({}, capacitorExports);
//# sourceMappingURL=plugin.js.map
