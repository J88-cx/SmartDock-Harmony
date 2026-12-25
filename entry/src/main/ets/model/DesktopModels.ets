export enum SmartDockLayoutMode {
  Desktop = 'desktop',
  Tablet = 'tablet'
}

export enum ScreenSizeClass {
  Small = 'small',
  Medium = 'medium',
  Large = 'large',
  Ultra = 'ultra'
}

export enum RightWidgetSurfaceOwnership {
  ProviderOwned = 'PROVIDER_OWNED',
  HostOwned = 'HOST_OWNED'
}

export enum RightWidgetCategory {
  ThirdPartyNative = 'THIRD_PARTY_NATIVE',
  AdaptedTransparent = 'ADAPTED_TRANSPARENT',
  SmartDockNative = 'SMARTDOCK_NATIVE'
}

export interface DockAppModel {
  id: string;
  name: string;
  bundleName: string;
  abilityName?: string;
  moduleName?: string;
  userId?: number;
  accent: string;
  pinned: boolean;
  running: boolean;
}

export interface DesktopAppGridItem {
  id: string;
  appKey: string;
  page: number;
  cellX: number;
  cellY: number;
  spanX: number;
  spanY: number;
}

export interface DesktopWidgetModel {
  id: string;
  provider?: string;
  title: string;
  subtitle: string;
  page: number;
  cellX: number;
  cellY: number;
  spanX: number;
  spanY: number;
  defaultSpanX?: number;
  defaultSpanY?: number;
  opacity?: number;
  cornerRadiusVp?: number;
  locked?: boolean;
  accent?: string;
}

export interface RightWidgetInsetFractions {
  left: number;
  top: number;
  right: number;
  bottom: number;
}

export interface RightWidgetProviderProfile {
  id: string;
  packageNames: string[];
  widgetCategory: RightWidgetCategory;
  fixedInsetsFractions: RightWidgetInsetFractions;
  surfaceFillColor?: string;
  allowDetectedAutoFill: boolean;
  maxAutoFillScale: number;
  maxAutoFillSideFraction: number;
  minSpanX: number;
  maxSpanX: number;
  minSpanY: number;
  maxSpanY: number;
}

export interface RightPanelWidgetItem {
  id: string;
  appWidgetId: number;
  provider: string;
  page: number;
  cellX: number;
  cellY: number;
  spanX: number;
  spanY: number;
  defaultSpanX: number;
  defaultSpanY: number;
  opacity: number;
  cornerRadiusVp: number;
  locked: boolean;
  widgetCategory: RightWidgetCategory;
  surfaceOwnership: RightWidgetSurfaceOwnership;
}

export interface DesktopPageModel {
  page: number;
  columns: number;
  rows: number;
  apps: DesktopAppGridItem[];
  widgets: DesktopWidgetModel[];
}

export interface DesktopLayoutSnapshot {
  arrangementVersion?: number;
  layoutMode: SmartDockLayoutMode;
  columns: number;
  rows: number;
  pageCount?: number;
  currentPage?: number;
  homePage?: number;
  reservedEmptyPages?: string;
  dockApps: DockAppModel[];
  desktopApps: DesktopAppGridItem[];
  widgets: DesktopWidgetModel[];
  updatedAt: number;
}

export interface DesktopLayoutProfile {
  key: string;
  legacyKey: string;
  fallbackKeys: string[];
  screenSizeClass: ScreenSizeClass;
  widthVp: number;
  heightVp: number;
  displayId: number;
  widgetColumns: number;
  widgetRows: number;
  widgetSpacingVp: number;
  landscape: boolean;
  externalDisplay: boolean;
}

export interface MigrationCapability {
  id: string;
  title: string;
  androidSource: string;
  harmonyTarget: string;
  status: 'ready' | 'verify' | 'blocked';
}
