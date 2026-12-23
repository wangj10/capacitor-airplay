import { WebPlugin } from '@capacitor/core';
const WEB_UNAVAILABLE_ERROR = 'AirPlay is not available on Web. AirPlay is only available on iOS.';
export class AirPlayWeb extends WebPlugin {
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
//# sourceMappingURL=web.js.map