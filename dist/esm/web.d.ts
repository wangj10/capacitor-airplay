import { WebPlugin } from '@capacitor/core';
import type { AirPlayPlugin } from './definitions';
export declare class AirPlayWeb extends WebPlugin implements AirPlayPlugin {
    show(): Promise<void>;
    hide(): Promise<void>;
    isAvailable(): Promise<{
        available: boolean;
    }>;
}
