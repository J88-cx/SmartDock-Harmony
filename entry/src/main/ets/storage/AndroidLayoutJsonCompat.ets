import {
  DesktopAppGridItem,
  RightPanelWidgetItem,
  RightWidgetCategory,
  RightWidgetSurfaceOwnership
} from '../model/DesktopModels';

export interface AndroidDesktopGridImportResult {
  version: number;
  apps: DesktopAppGridItem[];
}

export interface AndroidRightWidgetImportResult {
  version: number;
  items: RightPanelWidgetItem[];
}

interface AndroidDesktopGridPayload {
  version?: number;
  apps?: AndroidDesktopAppGridItemJson[];
}

interface AndroidDesktopAppGridItemJson {
  id?: string;
  appKey?: string;
  page?: number;
  cellX?: number;
  cellY?: number;
  spanX?: number;
  spanY?: number;
}

interface AndroidRightWidgetPayload {
  version?: number;
  items?: AndroidRightWidgetItemJson[];
}

interface AndroidRightWidgetItemJson {
  id?: string;
  appWidgetId?: number;
  provider?: string;
  page?: number;
  cellX?: number;
  cellY?: number;
  spanX?: number;
  spanY?: number;
  defaultSpanX?: number;
  defaultSpanY?: number;
  opacity?: number;
  cornerRadiusDp?: number;
  locked?: boolean;
  widgetCategory?: string;
}

export class AndroidLayoutJsonCompat {
  static readonly DESKTOP_GRID_VERSION: number = 2;
  static readonly RIGHT_WIDGET_VERSION: number = 9;

  static parseDesktopGrid(raw: string): AndroidDesktopGridImportResult {
    const trimmed = raw.trimStart();
    const parsed = JSON.parse(raw);
    const payload = trimmed.startsWith('[')
      ? { version: 1, apps: parsed as AndroidDesktopAppGridItemJson[] }
      : parsed as AndroidDesktopGridPayload;
    const rawItems = payload.apps ?? [];
    const apps: DesktopAppGridItem[] = [];

    rawItems.forEach((item: AndroidDesktopAppGridItemJson, index: number) => {
      const converted = AndroidLayoutJsonCompat.toDesktopAppGridItem(item, index);
      if (converted !== undefined) {
        apps.push(converted);
      }
    });

    return {
      version: payload.version ?? 1,
      apps
    };
  }

  static parseRightWidgets(raw: string): AndroidRightWidgetImportResult {
    const trimmed = raw.trimStart();
    const parsed = JSON.parse(raw);
    const payload = trimmed.startsWith('[')
      ? { version: 1, items: parsed as AndroidRightWidgetItemJson[] }
      : parsed as AndroidRightWidgetPayload;
    const rawItems = payload.items ?? [];
    const items: RightPanelWidgetItem[] = [];

    rawItems.forEach((item: AndroidRightWidgetItemJson) => {
      const converted = AndroidLayoutJsonCompat.toRightPanelWidgetItem(item);
      if (converted !== undefined) {
        items.push(converted);
      }
    });

    return {
      version: payload.version ?? 1,
      items
    };
  }

  static serializeDesktopGrid(apps: DesktopAppGridItem[]): string {
    return JSON.stringify({
      version: AndroidLayoutJsonCompat.DESKTOP_GRID_VERSION,
      apps
    });
  }

  static serializeRightWidgets(items: RightPanelWidgetItem[]): string {
    return JSON.stringify({
      version: AndroidLayoutJsonCompat.RIGHT_WIDGET_VERSION,
      items: items.map((item: RightPanelWidgetItem) => {
        return {
          id: item.id,
          appWidgetId: item.appWidgetId,
          provider: item.provider,
          page: item.page,
          cellX: item.cellX,
          cellY: item.cellY,
          spanX: item.spanX,
          spanY: item.spanY,
          defaultSpanX: item.defaultSpanX,
          defaultSpanY: item.defaultSpanY,
          opacity: item.opacity,
          cornerRadiusDp: item.cornerRadiusVp,
          locked: item.locked,
          widgetCategory: item.widgetCategory
        };
      })
    });
  }

  private static toDesktopAppGridItem(
    item: AndroidDesktopAppGridItemJson,
    index: number
  ): DesktopAppGridItem | undefined {
    if (item.appKey === undefined || item.cellX === undefined || item.cellY === undefined) {
      return undefined;
    }

    return {
      id: item.id?.length ? item.id : 'app:' + item.appKey + ':' + index,
      appKey: item.appKey,
      page: Math.max(0, item.page ?? 0),
      cellX: Math.max(0, item.cellX),
      cellY: Math.max(0, item.cellY),
      spanX: Math.max(1, item.spanX ?? 1),
      spanY: Math.max(1, item.spanY ?? 1)
    };
  }

  private static toRightPanelWidgetItem(item: AndroidRightWidgetItemJson): RightPanelWidgetItem | undefined {
    if (item.id === undefined ||
      item.appWidgetId === undefined ||
      item.provider === undefined ||
      item.cellX === undefined ||
      item.cellY === undefined ||
      item.spanX === undefined ||
      item.spanY === undefined) {
      return undefined;
    }

    const widgetCategory = AndroidLayoutJsonCompat.parseWidgetCategory(item.widgetCategory);
    const spanX = Math.max(1, item.spanX);
    const spanY = Math.max(1, item.spanY);

    return {
      id: item.id,
      appWidgetId: item.appWidgetId,
      provider: item.provider,
      page: Math.max(0, item.page ?? 0),
      cellX: Math.max(0, item.cellX),
      cellY: Math.max(0, item.cellY),
      spanX,
      spanY,
      defaultSpanX: Math.max(1, item.defaultSpanX ?? spanX),
      defaultSpanY: Math.max(1, item.defaultSpanY ?? spanY),
      opacity: AndroidLayoutJsonCompat.clamp(item.opacity ?? 1, 0.15, 1),
      cornerRadiusVp: AndroidLayoutJsonCompat.clamp(item.cornerRadiusDp ?? 24, 0, 36),
      locked: item.locked ?? false,
      widgetCategory,
      surfaceOwnership: AndroidLayoutJsonCompat.surfaceOwnership(widgetCategory)
    };
  }

  private static parseWidgetCategory(value?: string): RightWidgetCategory {
    if (value === RightWidgetCategory.AdaptedTransparent) {
      return RightWidgetCategory.AdaptedTransparent;
    }
    if (value === RightWidgetCategory.SmartDockNative) {
      return RightWidgetCategory.SmartDockNative;
    }
    return RightWidgetCategory.ThirdPartyNative;
  }

  private static surfaceOwnership(category: RightWidgetCategory): RightWidgetSurfaceOwnership {
    return category === RightWidgetCategory.ThirdPartyNative
      ? RightWidgetSurfaceOwnership.ProviderOwned
      : RightWidgetSurfaceOwnership.HostOwned;
  }

  private static clamp(value: number, minValue: number, maxValue: number): number {
    return Math.max(minValue, Math.min(maxValue, value));
  }
}
