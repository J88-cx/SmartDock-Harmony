import { DesktopLayoutProfile, ScreenSizeClass } from '../model/DesktopModels';

export interface DesktopLayoutProfileInput {
  widthVp: number;
  heightVp: number;
  displayId?: number;
  displayName?: string;
  displayUniqueId?: string;
}

interface GridShape {
  columns: number;
  rows: number;
}

export class DesktopLayoutProfileResolver {
  static resolve(input: DesktopLayoutProfileInput): DesktopLayoutProfile {
    const widthVp = Math.max(1, Math.round(input.widthVp));
    const heightVp = Math.max(1, Math.round(input.heightVp));
    const displayId = input.displayId ?? 0;
    const shortSideVp = Math.min(widthVp, heightVp);
    const longSideVp = Math.max(widthVp, heightVp);
    const landscape = widthVp >= heightVp;
    const screenSizeClass = DesktopLayoutProfileResolver.screenSizeClass(shortSideVp, longSideVp);
    const grid = DesktopLayoutProfileResolver.widgetGridFor(screenSizeClass, landscape);
    const orientationKey = landscape ? 'landscape' : 'portrait';
    const displayKey = DesktopLayoutProfileResolver.displayStorageKey(displayId, input.displayName, input.displayUniqueId);
    const legacyDisplayKey = DesktopLayoutProfileResolver.legacyDisplayStorageKey(displayId, input.displayName);
    const legacySizeClass = DesktopLayoutProfileResolver.legacySizeClass(displayId, shortSideVp, longSideVp);
    const legacyKey = legacySizeClass + '_' + orientationKey + '_' + grid.columns + 'x' + grid.rows;
    const coarseSizeClassKey = screenSizeClass + '_' + orientationKey + '_' + grid.columns + 'x' + grid.rows;
    const exactLegacyKey = legacySizeClass + '_' + orientationKey + '_' + widthVp + 'x' + heightVp + '_' +
      displayKey + '_' + grid.columns + 'x' + grid.rows;
    const exactLegacyKeyWithLegacyDisplay = legacySizeClass + '_' + orientationKey + '_' + widthVp + 'x' +
      heightVp + '_' + legacyDisplayKey + '_' + grid.columns + 'x' + grid.rows;
    const exactSizeClassKey = screenSizeClass + '_' + orientationKey + '_' + widthVp + 'x' + heightVp + '_' +
      displayKey + '_' + grid.columns + 'x' + grid.rows;
    const exactSizeClassKeyWithLegacyDisplay = screenSizeClass + '_' + orientationKey + '_' + widthVp + 'x' +
      heightVp + '_' + legacyDisplayKey + '_' + grid.columns + 'x' + grid.rows;
    const key = DesktopLayoutProfileResolver.usesSharedLargeScreenProfile(shortSideVp, longSideVp, landscape)
      ? 'large_screen_' + orientationKey
      : exactSizeClassKey;

    return {
      key,
      legacyKey,
      fallbackKeys: [
        exactSizeClassKey,
        exactSizeClassKeyWithLegacyDisplay,
        exactLegacyKey,
        exactLegacyKeyWithLegacyDisplay,
        coarseSizeClassKey,
        legacyKey
      ].filter((value: string, index: number, items: string[]) => value !== key && items.indexOf(value) === index),
      screenSizeClass,
      widthVp,
      heightVp,
      displayId,
      widgetColumns: grid.columns,
      widgetRows: grid.rows,
      widgetSpacingVp: 8,
      landscape,
      externalDisplay: displayId !== 0
    };
  }

  private static legacySizeClass(displayId: number, shortSideVp: number, longSideVp: number): string {
    if (displayId !== 0 && longSideVp >= 1200) {
      return 'external_wide';
    }
    if (displayId !== 0) {
      return 'external';
    }
    if (shortSideVp >= 720 && longSideVp >= 1100) {
      return 'desktop';
    }
    if (shortSideVp >= 600) {
      return 'tablet';
    }
    return 'phone';
  }

  private static screenSizeClass(shortSideVp: number, longSideVp: number): ScreenSizeClass {
    if (shortSideVp < 500 || longSideVp < 900) {
      return ScreenSizeClass.Small;
    }
    if (shortSideVp < 650 || longSideVp < 1200) {
      return ScreenSizeClass.Medium;
    }
    if (shortSideVp < 820 || longSideVp < 1600) {
      return ScreenSizeClass.Large;
    }
    return ScreenSizeClass.Ultra;
  }

  private static usesSharedLargeScreenProfile(shortSideVp: number, longSideVp: number, landscape: boolean): boolean {
    return landscape && shortSideVp >= 720 && longSideVp >= 1100;
  }

  private static widgetGridFor(screenSizeClass: ScreenSizeClass, landscape: boolean): GridShape {
    if (screenSizeClass === ScreenSizeClass.Small) {
      return landscape ? { columns: 5, rows: 4 } : { columns: 4, rows: 5 };
    }
    if (screenSizeClass === ScreenSizeClass.Medium) {
      return landscape ? { columns: 6, rows: 6 } : { columns: 5, rows: 6 };
    }
    if (screenSizeClass === ScreenSizeClass.Ultra) {
      return landscape ? { columns: 8, rows: 8 } : { columns: 6, rows: 8 };
    }
    return { columns: 6, rows: 8 };
  }

  private static displayStorageKey(displayId: number, displayName?: string, displayUniqueId?: string): string {
    if (displayId === 0) {
      return 'default';
    }
    return [displayUniqueId, DesktopLayoutProfileResolver.legacyDisplayStorageKey(displayId, displayName)]
      .filter((value?: string) => value !== undefined && value.length > 0)
      .map((value: string) => DesktopLayoutProfileResolver.safeKey(value))
      .filter((value: string, index: number, items: string[]) => items.indexOf(value) === index)
      .join('_');
  }

  private static legacyDisplayStorageKey(displayId: number, displayName?: string): string {
    if (displayId === 0) {
      return 'default';
    }
    return DesktopLayoutProfileResolver.safeKey(displayName?.length ? displayName : 'display_' + displayId);
  }

  private static safeKey(value: string): string {
    return value.toLowerCase().replace(/[^a-z0-9_.-]/g, '_').replace(/^_+|_+$/g, '') || 'default';
  }
}
