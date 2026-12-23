import { registerPlugin } from '@capacitor/core';
const AirPlay = registerPlugin('AirPlay', {
    web: () => import('./web').then((m) => new m.AirPlayWeb()),
});
export * from './definitions';
export { AirPlay };
//# sourceMappingURL=index.js.map