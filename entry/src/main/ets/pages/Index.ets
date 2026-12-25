import { AbilityConstant, common } from '@kit.AbilityKit';
import {
  DesktopAppGridItem,
  DesktopLayoutSnapshot,
  DesktopWidgetModel,
  DockAppModel,
  SmartDockLayoutMode
} from '../model/DesktopModels';
import { DEFAULT_SMARTDOCK_SETTINGS, DisplayThemeMode, DockActivationMethod, LaunchMode, SmartDockSettings } from '../model/SettingsModels';
import {
  HarmonyAppCatalogPort,
  HarmonyAppLaunchPort,
  HarmonySystemSettingsPort,
  HarmonyWallpaperPickerPort,
  LaunchRequest,
  LaunchWindowRect
} from '../platform/SmartDockPlatformPorts';
import { DesktopLayoutStore } from '../storage/DesktopLayoutStore';
import { SmartDockSettingsStore } from '../storage/SmartDockSettingsStore';
import { AppDrawerSearchUtils } from '../utils/AppDrawerSearchUtils';
import { SmartDockHomeState } from '../viewmodel/SmartDockHomeState';

const HOME_STATE = new SmartDockHomeState();

interface NotificationPreviewModel {
  id: string;
  appName: string;
  title: string;
  text: string;
  clearable: boolean;
  actions: string[];
  accent: string;
}

interface DesktopCellPosition {
  page: number;
  cellX: number;
  cellY: number;
}

interface DesktopGridBounds {
  minColumns: number;
  maxColumns: number;
  defaultColumns: number;
  minRows: number;
  maxRows: number;
  defaultRows: number;
}

interface FloatingPoint {
  x: number;
  y: number;
}

interface DesktopDockMetrics {
  heightVp: number;
  bottomMarginVp: number;
  horizontalPaddingVp: number;
  verticalPaddingVp: number;
  minWidthVp: number;
  maxWidthRatio: number;
  itemSizeVp: number;
  minItemSizeVp: number;
  iconSizeVp: number;
  minIconSizeVp: number;
}

interface RightWidgetProviderModel {
  id: string;
  title: string;
  subtitle: string;
  spanX: number;
  spanY: number;
  accent: string;
}

const DESKTOP_LAYOUT_ARRANGEMENT_VERSION = 3;
const DESKTOP_MAX_PAGES = 12;
const DESKTOP_PAGE_SWIPE_THRESHOLD_VP = 64;
const DESKTOP_PAGE_ANIMATION_DURATION_MS = 260;
const DESKTOP_PAGE_ENTER_DISTANCE_RATIO = 1.0;
const DESKTOP_LAYOUT_EDIT_SCALE = 0.82;
const DESKTOP_LAYOUT_EDIT_TRANSLATION_Y_VP = -28;
const DESKTOP_LAYOUT_EDIT_PANEL_HEIGHT_VP = 152;
const DESKTOP_LAYOUT_EDIT_PANEL_PREVIEW_GAP_VP = 38;
const RIGHT_WIDGET_EDITOR_PANEL_HEIGHT_VP = 230;
const RIGHT_WIDGET_EDITOR_AUTO_HIDE_DELAY_MS = 5600;
const DESKTOP_ICON_LONG_PRESS_MS = 520;
const DESKTOP_ICON_DRAG_SLOP_VP = 7;
const DESKTOP_DOCK_DROP_HIT_SLOP_VP = 18;
const DESKTOP_DRAG_EDGE_HOT_ZONE_VP = 54;
const DESKTOP_DRAG_EDGE_TRAVEL_VP = 42;
const DESKTOP_FLOATING_MENU_SIDE_GAP_VP = 16;
const TABLET_COMPACT_SMALLEST_WIDTH_VP = 600;
const TABLET_COMPACT_SHORT_SIDE_VP = 480;
const TABLET_PAGE_INDICATOR_HEIGHT_VP = 18;
const TABLET_PAGE_INDICATOR_DISABLED_BOTTOM_GAP_VP = 18;
const TABLET_GRID_TOP_CLEARANCE_VP = 24;
const TABLET_GRID_EDGE_GESTURE_CLEARANCE_VP = 18;
const TABLET_GRID_DOCK_CLEARANCE_VP = 52;
const TABLET_GRID_BOTTOM_CLEARANCE_VP = 36;
const TABLET_GRID_HORIZONTAL_MARGIN_RATIO = 0.08;
const TABLET_GRID_HORIZONTAL_MARGIN_PORT_RATIO = 0.06;
const TABLET_COMPACT_GRID_TOP_CLEARANCE_VP = 14;
const TABLET_COMPACT_LAND_GRID_TOP_CLEARANCE_VP = 8;
const TABLET_COMPACT_GRID_EDGE_GESTURE_CLEARANCE_VP = 8;
const TABLET_COMPACT_GRID_DOCK_CLEARANCE_VP = 18;
const TABLET_COMPACT_GRID_BOTTOM_CLEARANCE_VP = 18;
const TABLET_COMPACT_GRID_HORIZONTAL_MARGIN_RATIO = 0.04;
const TABLET_COMPACT_LAND_GRID_HORIZONTAL_MARGIN_RATIO = 0.035;

const NOTIFICATION_PREVIEW_ITEMS: NotificationPreviewModel[] = [
  {
    id: 'calendar',
    appName: 'Calendar',
    title: 'Today',
    text: '2 events and 1 reminder',
    clearable: true,
    actions: ['Open', 'Snooze'],
    accent: '#FF8468'
  },
  {
    id: 'music',
    appName: 'Music',
    title: 'Now playing',
    text: 'SmartDock migration playlist',
    clearable: false,
    actions: ['Back', 'Pause', 'Next'],
    accent: '#A879F7'
  },
  {
    id: 'downloads',
    appName: 'Files',
    title: 'Download complete',
    text: 'entry-default-unsigned.hap',
    clearable: true,
    actions: ['View'],
    accent: '#4E8DF7'
  }
];

const RIGHT_WIDGET_PROVIDER_MODELS: RightWidgetProviderModel[] = [
  {
    id: 'smartdock.weather',
    title: 'Weather',
    subtitle: '天气和空气质量',
    spanX: 3,
    spanY: 2,
    accent: '#4E8DF7'
  },
  {
    id: 'smartdock.today',
    title: 'Today',
    subtitle: '日程和提醒事项',
    spanX: 3,
    spanY: 2,
    accent: '#26A69A'
  },
  {
    id: 'smartdock.notes',
    title: 'Notes',
    subtitle: '速记和待办',
    spanX: 2,
    spanY: 2,
    accent: '#FF8A65'
  },
  {
    id: 'smartdock.system',
    title: 'System',
    subtitle: '电量、网络和设备状态',
    spanX: 4,
    spanY: 2,
    accent: '#B388FF'
  }
];

@Entry
@Component
struct Index {
  @State private currentPage: number = 0;
  @State private desktopHomePage: number = 0;
  @State private desktopPageCountValue: number = 1;
  @State private reservedEmptyDesktopPages: string = '';
  @State private desktopPageTransitionActive: boolean = false;
  @State private desktopPageTransitionOutgoingPage: number = -1;
  @State private desktopPageTransitionDirection: number = 0;
  @State private desktopPageTransitionProgress: number = 1;
  @State private appDrawerVisible: boolean = false;
  @State private recentTasksVisible: boolean = false;
  @State private notificationPanelVisible: boolean = false;
  @State private desktopMenuVisible: boolean = false;
  @State private desktopMenuAnchorX: number = 0;
  @State private desktopMenuAnchorY: number = 0;
  @State private desktopMenuPane: string = 'main';
  @State private desktopAppMenuVisible: boolean = false;
  @State private desktopAppMenuItemId: string = '';
  @State private desktopAppMenuAnchorX: number = 0;
  @State private desktopAppMenuAnchorY: number = 0;
  @State private desktopAppMenuPane: string = 'main';
  @State private dockAppMenuVisible: boolean = false;
  @State private dockAppMenuAppId: string = '';
  @State private dockAppMenuAnchorX: number = 0;
  @State private dockAppMenuAnchorY: number = 0;
  @State private dockAppMenuPane: string = 'main';
  @State private addDesktopAppPanelVisible: boolean = false;
  @State private addRightWidgetPanelVisible: boolean = false;
  @State private desktopEditMode: boolean = false;
  @State private desktopEditCategory: string = 'icon_size';
  @State private selectedDesktopAppId: string = '';
  @State private rightWidgetEditMode: boolean = false;
  @State private selectedRightWidgetId: string = '';
  @State private rightWidgetEditorHidden: boolean = false;
  @State private desktopStatusText: string = '';
  @State private desktopWallpaperUri: string = DEFAULT_SMARTDOCK_SETTINGS.desktopWallpaperUri;
  @State private tabletDesktopWallpaperUri: string = DEFAULT_SMARTDOCK_SETTINGS.tabletDesktopWallpaperUri;
  @State private viewportWidthVp: number = 0;
  @State private viewportHeightVp: number = 0;
  @State private desktopGridWidthVp: number = 0;
  @State private desktopGridHeightVp: number = 0;
  @State private draggingDesktopAppId: string = '';
  @State private desktopDragOffsetX: number = 0;
  @State private desktopDragOffsetY: number = 0;
  @State private desktopDragTargetPage: number = 0;
  @State private desktopDragTargetCellX: number = -1;
  @State private desktopDragTargetCellY: number = -1;
  @State private desktopDragArmedAppId: string = '';
  @State private desktopDragOverDock: boolean = false;
  @State private draggingRightWidgetId: string = '';
  @State private rightWidgetDragOffsetX: number = 0;
  @State private rightWidgetDragOffsetY: number = 0;
  @State private rightWidgetDragTargetPage: number = 0;
  @State private rightWidgetDragTargetCellX: number = -1;
  @State private rightWidgetDragTargetCellY: number = -1;
  @State private dockDragArmedAppId: string = '';
  @State private draggingDockAppId: string = '';
  @State private dockDragOffsetX: number = 0;
  @State private dockDragOffsetY: number = 0;
  @State private dockDragTargetCellX: number = -1;
  @State private dockDragTargetCellY: number = -1;
  @State private dockVisible: boolean = true;
  @State private desktopDockVisibleBeforeEdit: boolean = true;
  @State private desktopLayoutMode: SmartDockLayoutMode = DEFAULT_SMARTDOCK_SETTINGS.desktopLayoutMode;
  @State private desktopDockEnabled: boolean = DEFAULT_SMARTDOCK_SETTINGS.desktopDockEnabled;
  @State private displayThemeMode: DisplayThemeMode = DEFAULT_SMARTDOCK_SETTINGS.displayThemeMode;
  @State private displayAccentColor: string = DEFAULT_SMARTDOCK_SETTINGS.displayAccentColor;
  @State private desktopColumns: number = DEFAULT_SMARTDOCK_SETTINGS.desktopColumns;
  @State private desktopRows: number = DEFAULT_SMARTDOCK_SETTINGS.desktopRows;
  @State private tabletDesktopColumns: number = DEFAULT_SMARTDOCK_SETTINGS.tabletDesktopColumns;
  @State private tabletDesktopRows: number = DEFAULT_SMARTDOCK_SETTINGS.tabletDesktopRows;
  @State private desktopIconSizeVp: number = DEFAULT_SMARTDOCK_SETTINGS.desktopIconSizeVp;
  @State private desktopLabelSizeSp: number = DEFAULT_SMARTDOCK_SETTINGS.desktopLabelSizeSp;
  @State private singleLineLabels: boolean = DEFAULT_SMARTDOCK_SETTINGS.singleLineLabels;
  @State private lockLandscape: boolean = DEFAULT_SMARTDOCK_SETTINGS.lockLandscape;
  @State private dockActivationMethod: DockActivationMethod = DEFAULT_SMARTDOCK_SETTINGS.dockActivationMethod;
  @State private dockActivationAreaVp: number = DEFAULT_SMARTDOCK_SETTINGS.dockActivationAreaVp;
  @State private handleOpacity: number = DEFAULT_SMARTDOCK_SETTINGS.handleOpacity;
  @State private handlePosition: string = DEFAULT_SMARTDOCK_SETTINGS.handlePosition;
  @State private dockHeightVp: number = DEFAULT_SMARTDOCK_SETTINGS.dockHeightVp;
  @State private maxRunningAppsPortrait: number = DEFAULT_SMARTDOCK_SETTINGS.maxRunningAppsPortrait;
  @State private appMenuFullscreen: boolean = DEFAULT_SMARTDOCK_SETTINGS.appMenuFullscreen;
  @State private appMenuWidthVp: number = DEFAULT_SMARTDOCK_SETTINGS.appMenuWidthVp;
  @State private appMenuHeightVp: number = DEFAULT_SMARTDOCK_SETTINGS.appMenuHeightVp;
  @State private appMenuColumns: number = DEFAULT_SMARTDOCK_SETTINGS.appMenuColumns;
  @State private centerAppMenu: boolean = DEFAULT_SMARTDOCK_SETTINGS.centerAppMenu;
  @State private appDrawerQuery: string = '';
  @State private appDrawerSection: string = '';
  @State private enableAppHidingGrid: boolean = DEFAULT_SMARTDOCK_SETTINGS.enableAppHidingGrid;
  @State private hiddenAppsGrid: string = DEFAULT_SMARTDOCK_SETTINGS.hiddenAppsGrid;
  @State private userName: string = DEFAULT_SMARTDOCK_SETTINGS.userName;
  @State private enableNavApps: boolean = DEFAULT_SMARTDOCK_SETTINGS.enableNavApps;
  @State private enableNavBack: boolean = DEFAULT_SMARTDOCK_SETTINGS.enableNavBack;
  @State private enableNavHome: boolean = DEFAULT_SMARTDOCK_SETTINGS.enableNavHome;
  @State private enableNavRecents: boolean = DEFAULT_SMARTDOCK_SETTINGS.enableNavRecents;
  @State private enableNavAssist: boolean = DEFAULT_SMARTDOCK_SETTINGS.enableNavAssist;
  @State private enableQuickNotifications: boolean = DEFAULT_SMARTDOCK_SETTINGS.enableQuickNotifications;
  @State private enableQuickBluetooth: boolean = DEFAULT_SMARTDOCK_SETTINGS.enableQuickBluetooth;
  @State private enableQuickBattery: boolean = DEFAULT_SMARTDOCK_SETTINGS.enableQuickBattery;
  @State private showBatteryLevel: boolean = DEFAULT_SMARTDOCK_SETTINGS.showBatteryLevel;
  @State private enableQuickWifi: boolean = DEFAULT_SMARTDOCK_SETTINGS.enableQuickWifi;
  @State private enableQuickVolume: boolean = DEFAULT_SMARTDOCK_SETTINGS.enableQuickVolume;
  @State private enableQuickDate: boolean = DEFAULT_SMARTDOCK_SETTINGS.enableQuickDate;
  @State private enableQuickPin: boolean = DEFAULT_SMARTDOCK_SETTINGS.enableQuickPin;
  @State private showNotifications: boolean = DEFAULT_SMARTDOCK_SETTINGS.showNotifications;
  @State private enableNotificationPanel: boolean = DEFAULT_SMARTDOCK_SETTINGS.enableNotificationPanel;
  @State private dockTimeFormat: string = DEFAULT_SMARTDOCK_SETTINGS.dockTimeFormat;
  @State private doubleTapAction: string = DEFAULT_SMARTDOCK_SETTINGS.doubleTapAction;
  @State private launchMode: LaunchMode = DEFAULT_SMARTDOCK_SETTINGS.launchMode;
  @State private notificationPreviews: NotificationPreviewModel[] = NOTIFICATION_PREVIEW_ITEMS;
  @State private catalogApps: DockAppModel[] = HOME_STATE.dockApps;
  @State private dockApps: DockAppModel[] = HOME_STATE.dockApps;
  @State private desktopApps: DesktopAppGridItem[] = HOME_STATE.desktopApps;
  @State private widgets: DesktopWidgetModel[] = HOME_STATE.widgets;
  private readonly layoutStore = new DesktopLayoutStore();
  private readonly settingsStore = new SmartDockSettingsStore();
  private desktopIconLongPressTimer: number = -1;
  private desktopIconTouchAppId: string = '';
  private desktopIconTouchDownX: number = 0;
  private desktopIconTouchDownY: number = 0;
  private desktopIconTouchLastX: number = 0;
  private desktopIconTouchLastY: number = 0;
  private desktopIconTouchMoved: boolean = false;
  private desktopIconLongPressArmed: boolean = false;
  private desktopSuppressClickAppId: string = '';
  private dockIconLongPressTimer: number = -1;
  private dockIconTouchAppId: string = '';
  private dockIconTouchDownX: number = 0;
  private dockIconTouchDownY: number = 0;
  private dockIconTouchMoved: boolean = false;
  private dockIconLongPressArmed: boolean = false;
  private dockSuppressClickAppId: string = '';
  private desktopPageTransitionTimer: number = -1;
  private desktopPageTransitionGeneration: number = 0;
  private rightWidgetEditorAutoHideTimer: number = -1;

  aboutToAppear(): void {
    this.loadSettings();
    this.loadInitialLayout();
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      this.DesktopWallpaper()

      if (this.desktopLayoutMode === SmartDockLayoutMode.Tablet) {
        this.TabletLauncherSurface()
      } else {
        Column() {
          this.TopBar()
          this.DesktopCommandBar()
          this.DesktopSurface()
        }
        .height('100%')
        .width('100%')
        .padding({ left: 24, right: 24, top: 18, bottom: this.desktopDockEnabled && this.dockVisible ? 118 : 24 })
        .backgroundColor(this.desktopBackdropColor())
      }

      if (this.desktopStatusText.length > 0) {
        this.DesktopStatusToast()
      }

      if (this.appDrawerVisible) {
        this.AppDrawer()
      }

      if (this.recentTasksVisible) {
        this.RecentTaskPanel()
      }

      if (this.notificationPanelVisible) {
        this.NotificationPanel()
      }

      if (this.desktopMenuVisible) {
        this.DesktopContextMenu()
      }

      if (this.desktopAppMenuVisible) {
        this.DesktopAppContextMenu()
      }

      if (this.dockAppMenuVisible) {
        this.DockAppContextMenu()
      }

      if (this.addDesktopAppPanelVisible) {
        this.AddDesktopAppPanel()
      }

      if (this.addRightWidgetPanelVisible) {
        this.RightWidgetPickerPanel()
      }

      if (this.rightWidgetEditMode) {
        if (this.rightWidgetEditorHidden) {
          this.RightWidgetEditorCollapsedHandle()
        } else {
          this.RightWidgetEditorPanel()
        }
      }

      if (this.desktopEditMode) {
        this.DesktopEditPanel()
      }

      if (this.desktopDockEnabled && this.dockVisible) {
        this.Dock()
      }

      if (this.desktopDockEnabled && !this.dockVisible && !this.desktopEditMode) {
        this.DockActivator()
      }
    }
    .height('100%')
    .width('100%')
    .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.CUTOUT], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM, SafeAreaEdge.START, SafeAreaEdge.END])
    .onAreaChange((_oldValue: Area, newValue: Area) => {
      const previousColumns = this.effectiveDesktopColumns();
      const previousRows = this.effectiveDesktopRows();
      this.viewportWidthVp = this.lengthToNumber(newValue.width);
      this.viewportHeightVp = this.lengthToNumber(newValue.height);
      const nextColumns = this.effectiveDesktopColumns();
      const nextRows = this.effectiveDesktopRows();
      if (previousColumns !== nextColumns || previousRows !== nextRows) {
        this.reflowDesktopAppsForGrid();
      }
    })
  }

  @Builder
  private DesktopWallpaper() {
    if (this.activeDesktopWallpaperUri().length > 0) {
      Image(this.activeDesktopWallpaperUri())
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
    } else {
      Image($r('app.media.test_wallpaper'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
    }
  }

  @Builder
  private TopBar() {
    Row() {
      Column() {
        Text('SmartDock Harmony')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.topPrimaryTextColor())
        Text('Launcher and Dock migration preview')
          .fontSize(13)
          .fontColor(this.topSecondaryTextColor())
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Button('Scope')
        .height(38)
        .fontSize(14)
        .backgroundColor('#2B3038')
        .fontColor('#F7F7F8')
        .onClick(() => {
          this.getUIContext().getRouter().pushUrl({ url: 'pages/MigrationScope' });
        })

      Button('Settings')
        .height(38)
        .fontSize(14)
        .margin({ left: 10 })
        .backgroundColor(this.displayAccentColor)
        .fontColor('#FFFFFF')
        .onClick(() => {
          this.getUIContext().getRouter().pushUrl({ url: 'pages/Settings' });
        })
    }
    .width('100%')
  }

  @Builder
  private DesktopCommandBar() {
    Column({ space: 8 }) {
      Row({ space: 8 }) {
        Button('Menu')
          .height(34)
          .layoutWeight(1)
          .fontSize(13)
          .backgroundColor('#252B35')
          .fontColor('#F7F7F8')
          .onClick(() => {
            this.openDesktopContextMenuAt(
              this.viewportWidthOrFallbackVp() - DESKTOP_FLOATING_MENU_SIDE_GAP_VP - this.actionMenuWidth() / 2,
              88
            );
          })

        Button(this.desktopEditMode ? 'Done' : 'Edit')
          .height(34)
          .layoutWeight(1)
          .fontSize(13)
          .backgroundColor(this.desktopEditMode ? this.displayAccentColor : '#252B35')
          .fontColor('#FFFFFF')
          .onClick(() => {
            this.toggleDesktopEditMode();
          })

        Button('Add')
          .height(34)
          .layoutWeight(1)
          .fontSize(13)
          .backgroundColor('#252B35')
          .fontColor('#F7F7F8')
          .onClick(() => {
            this.openAddDesktopAppPanel();
          })

        Button('Wall')
          .height(34)
          .layoutWeight(1)
          .fontSize(13)
          .backgroundColor('#252B35')
          .fontColor('#F7F7F8')
          .onClick(() => {
            this.chooseDesktopWallpaper();
          })
      }
      .width('100%')

      Row({ space: 8 }) {
        Button('<')
          .width(38)
          .height(30)
          .fontSize(14)
          .backgroundColor('#252B35')
          .fontColor('#F7F7F8')
          .enabled(this.currentPage > 0)
          .onClick(() => {
            this.goToDesktopPageAndPersist(this.currentPage - 1);
          })

        Text(this.desktopPageLabel())
          .fontSize(12)
          .fontColor('#D9DEE7')
          .height(30)
          .padding({ left: 12, right: 12 })
          .backgroundColor('#1C222C')
          .borderRadius(8)

        Button('>')
          .width(38)
          .height(30)
          .fontSize(14)
          .backgroundColor('#252B35')
          .fontColor('#F7F7F8')
          .enabled(this.currentPage + 1 < this.desktopPageCount())
          .onClick(() => {
            this.goToDesktopPageAndPersist(this.currentPage + 1);
          })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .margin({ top: 12 })
  }

  @Builder
  private TabletLauncherSurface() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
        this.DesktopAppGrid()
      }
      .width('100%')
      .height('100%')
      .padding({
        left: this.tabletWorkspaceStartMarginVp(),
        right: this.tabletWorkspaceEndMarginVp(),
        top: this.tabletWorkspaceTopMarginVp(),
        bottom: this.tabletWorkspaceBottomMarginVp()
      })
      .backgroundColor(this.desktopBackdropColor())

      this.DesktopPageIndicator()
    }
    .width('100%')
    .height('100%')
    .onTouch((event: TouchEvent) => {
      this.captureDesktopSurfaceTouch(event);
    })
    .onClick(() => {
      if (this.desktopSuppressClickAppId.length > 0 || this.dockSuppressClickAppId.length > 0) {
        return;
      }
      if (this.rightWidgetEditMode && this.draggingRightWidgetId.length === 0) {
        this.finishRightWidgetEditMode();
        return;
      }
      if (this.desktopEditMode && this.draggingDesktopAppId.length === 0) {
        this.finishDesktopEditMode();
        return;
      }
      if (this.draggingDockAppId.length > 0 || this.dockDragArmedAppId.length > 0) {
        return;
      }
      this.desktopMenuVisible = false;
      this.desktopAppMenuVisible = false;
      this.dockAppMenuVisible = false;
    })
    .gesture(
      GestureGroup(GestureMode.Parallel,
        TapGesture({ count: 2 })
          .onAction(() => {
            this.runDesktopDoubleTapAction();
          }),
        LongPressGesture({ duration: 520, repeat: false })
          .onAction(() => {
            if (this.desktopIconTouchAppId.length > 0 ||
              this.dockIconTouchAppId.length > 0 ||
              this.desktopDragArmedAppId.length > 0 ||
              this.dockDragArmedAppId.length > 0 ||
              this.draggingDesktopAppId.length > 0 ||
              this.draggingDockAppId.length > 0) {
              return;
            }
            this.openDesktopContextMenuAt();
          }),
        PinchGesture({ fingers: 2, distance: 8 })
          .onActionUpdate((event: GestureEvent) => {
            this.handleDesktopPinchEditGesture(event.scale);
          }),
        PanGesture({ fingers: 1, direction: PanDirection.Horizontal, distance: 18 })
          .onActionEnd((event: GestureEvent) => {
            this.handleDesktopPageSwipe(event);
          })
      )
    )
  }

  @Builder
  private DesktopSurface() {
    Stack({ alignContent: Alignment.Bottom }) {
      if (this.desktopLayoutMode === SmartDockLayoutMode.Tablet) {
        Column() {
          this.DesktopAppGrid()
        }
        .width('100%')
        .height('100%')
      } else {
        Row() {
          this.DesktopAppGrid()

          Column() {
            ForEach(this.currentPageWidgets(), (item: DesktopWidgetModel) => {
              this.WidgetCard(item)
            }, (item: DesktopWidgetModel) => item.id)
          }
          .width(300)
          .height('100%')
          .justifyContent(FlexAlign.Start)
          .margin({ left: 20 })
        }
        .width('100%')
        .height('100%')
      }

      this.DesktopPageIndicator()
    }
    .width('100%')
    .layoutWeight(1)
    .margin({ top: 18 })
    .onTouch((event: TouchEvent) => {
      this.captureDesktopSurfaceTouch(event);
    })
    .onClick(() => {
      if (this.desktopSuppressClickAppId.length > 0 || this.dockSuppressClickAppId.length > 0) {
        return;
      }
      if (this.rightWidgetEditMode && this.draggingRightWidgetId.length === 0) {
        this.finishRightWidgetEditMode();
        return;
      }
      if (this.desktopEditMode && this.draggingDesktopAppId.length === 0) {
        this.finishDesktopEditMode();
        return;
      }
      if (this.draggingDockAppId.length > 0 || this.dockDragArmedAppId.length > 0) {
        return;
      }
      this.desktopMenuVisible = false;
      this.desktopAppMenuVisible = false;
      this.dockAppMenuVisible = false;
    })
    .gesture(
      GestureGroup(GestureMode.Parallel,
        TapGesture({ count: 2 })
          .onAction(() => {
            this.runDesktopDoubleTapAction();
          }),
        PinchGesture({ fingers: 2, distance: 8 })
          .onActionUpdate((event: GestureEvent) => {
            this.handleDesktopPinchEditGesture(event.scale);
          }),
        PanGesture({ fingers: 1, direction: PanDirection.Horizontal, distance: 18 })
          .onActionEnd((event: GestureEvent) => {
            this.handleDesktopPageSwipe(event);
          })
      )
    )
  }

  @Builder
  private DesktopAppGrid() {
    Stack({ alignContent: Alignment.TopStart }) {
      if (this.desktopPageTransitionActive && this.desktopPageTransitionOutgoingPage >= 0) {
        Stack({ alignContent: Alignment.TopStart }) {
          this.DesktopPageContent(this.desktopPageTransitionOutgoingPage)
        }
        .width('100%')
        .height('100%')
        .translate({ x: this.desktopPageOutgoingTranslationX(), y: 0 })
        .opacity(this.desktopPageOutgoingOpacity())
        .enabled(false)
        .animation({ duration: DESKTOP_PAGE_ANIMATION_DURATION_MS, curve: Curve.EaseOut })
      }

      Stack({ alignContent: Alignment.TopStart }) {
        this.DesktopPageContent(this.currentPage)
      }
      .width('100%')
      .height('100%')
      .translate({ x: this.desktopPageIncomingTranslationX(), y: 0 })
      .opacity(this.desktopPageIncomingOpacity())
      .animation({ duration: DESKTOP_PAGE_ANIMATION_DURATION_MS, curve: Curve.EaseOut })

      if (this.desktopDragTargetVisible()) {
        Row()
          .width(this.desktopDragCellWidth())
          .height(this.desktopDragCellHeight())
          .borderRadius(12)
          .border({ width: 2, color: this.desktopDropIndicatorBorderColor() })
          .backgroundColor(this.desktopDropIndicatorFillColor())
          .position({ x: this.desktopDragIndicatorX(), y: this.desktopDragIndicatorY() })
      }

      if (this.rightWidgetDragTargetVisible()) {
        Row()
          .width(this.rightWidgetDragIndicatorWidth())
          .height(this.rightWidgetDragIndicatorHeight())
          .borderRadius(16)
          .border({ width: 2, color: '#FFFFFFFF' })
          .backgroundColor('#3AFFFFFF')
          .position({ x: this.rightWidgetDragIndicatorX(), y: this.rightWidgetDragIndicatorY() })
      }

      if (this.desktopDragCrossPageVisible()) {
        this.DesktopDragEdgeCue(this.desktopDragEdgeDirection(), this.desktopDragTargetPageLabel())
      }

      if (this.rightWidgetDragCrossPageVisible()) {
        this.DesktopDragEdgeCue(this.rightWidgetDragEdgeDirection(), this.rightWidgetDragTargetPageLabel())
      }

      if (this.dockDragTargetVisible()) {
        Row()
          .width(this.desktopDragCellWidth())
          .height(this.desktopDragCellHeight())
          .borderRadius(12)
          .border({ width: 2, color: this.dockDropIndicatorBorderColor() })
          .backgroundColor(this.dockDropIndicatorFillColor())
          .position({ x: this.dockDragIndicatorX(), y: this.dockDragIndicatorY() })
      }
    }
    .height('100%')
    .width('100%')
    .layoutWeight(1)
    .backgroundColor((this.desktopEditMode || this.rightWidgetEditMode) ? '#08121926' : '#00000000')
    .border({ width: (this.desktopEditMode || this.rightWidgetEditMode) ? 1 : 0, color: '#99FFFFFF' })
    .borderRadius((this.desktopEditMode || this.rightWidgetEditMode) ? 22 : (this.desktopLayoutMode === SmartDockLayoutMode.Tablet ? 0 : 12))
    .scale(this.desktopEditMode ? { x: DESKTOP_LAYOUT_EDIT_SCALE, y: DESKTOP_LAYOUT_EDIT_SCALE } : { x: 1, y: 1 })
    .translate({ x: 0, y: this.desktopEditMode ? DESKTOP_LAYOUT_EDIT_TRANSLATION_Y_VP : 0 })
    .opacity(this.desktopEditMode ? 0.96 : 1)
    .clip(false)
    .onAreaChange((_oldValue: Area, newValue: Area) => {
      this.desktopGridWidthVp = this.lengthToNumber(newValue.width);
      this.desktopGridHeightVp = this.lengthToNumber(newValue.height);
    })
  }

  @Builder
  private DesktopPageContent(page: number) {
    ForEach(this.pageWidgets(page), (item: DesktopWidgetModel) => {
      Stack() {
        this.RightWidgetTile(item)
      }
      .width(this.desktopWidgetWidth(item))
      .height(this.desktopWidgetHeight(item))
      .position({ x: this.desktopWidgetX(item), y: this.desktopWidgetY(item) })
    }, (item: DesktopWidgetModel) => `${item.id}:page:${page}`)

    ForEach(this.pageApps(page), (item: DesktopAppGridItem) => {
      Stack() {
        this.AppTile(item)
      }
      .width(this.desktopItemWidth(item))
      .height(this.desktopItemHeight(item))
      .position({ x: this.desktopItemX(item), y: this.desktopItemY(item) })
    }, (item: DesktopAppGridItem) => `${item.id}:page:${page}`)
  }

  @Builder
  private TabletWidgetStrip() {
    Scroll() {
      Row({ space: 12 }) {
        ForEach(this.currentPageWidgets(), (item: DesktopWidgetModel) => {
          this.WidgetCard(item)
        }, (item: DesktopWidgetModel) => item.id)
      }
      .height('100%')
    }
    .width('100%')
    .height('22%')
    .padding({ left: 20, right: 20, bottom: 32 })
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
  }

  @Builder
  private DesktopPageIndicator() {
    if (this.shouldShowDesktopPageIndicator()) {
      Row({ space: 7 }) {
        ForEach(this.desktopPageIndexes(), (page: number) => {
          Column({ space: 3 }) {
            Blank()
              .width(page === this.desktopHomePage ? 10 : 0)
              .height(2)
              .borderRadius(1)
              .backgroundColor(page === this.desktopHomePage ? '#F7F7F8' : '#00000000')

            Blank()
              .width(this.currentPage === page ? 24 : 9)
              .height(9)
              .borderRadius(5)
              .backgroundColor(this.currentPage === page ? this.displayAccentColor : '#4D5968')
          }
          .width(this.currentPage === page ? 28 : 16)
          .height(18)
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.goToDesktopPageAndPersist(page);
          })
        }, (page: number) => page.toString())
      }
      .height(28)
      .padding({ left: 10, right: 10 })
      .backgroundColor('#10151D')
      .borderRadius(14)
      .translate({ x: 0, y: this.desktopEditMode ? -10 : 0 })
      .margin({ bottom: this.desktopLayoutMode === SmartDockLayoutMode.Tablet ? this.tabletPageIndicatorBottomMarginVp() : 12 })
    }
  }

  @Builder
  private AppTile(item: DesktopAppGridItem) {
    Stack({ alignContent: Alignment.TopEnd }) {
      Column() {
        Stack() {
          Text(this.initials(this.appForKey(item.appKey)?.name ?? item.appKey))
            .fontSize(Math.max(15, Math.round(this.desktopIconSizeVp / 3)))
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
        }
        .width(this.desktopIconSizeVp)
        .height(this.desktopIconSizeVp)
        .borderRadius(18)
        .backgroundColor(this.appForKey(item.appKey)?.accent ?? this.displayAccentColor)

        Text(this.appForKey(item.appKey)?.name ?? item.appKey)
          .fontSize(this.desktopLabelSizeSp)
          .fontColor('#F7F7F8')
          .maxLines(this.singleLineLabels ? 1 : 2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .textAlign(TextAlign.Center)
          .width('100%')
          .margin({ top: 8 })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)

      if (this.desktopEditMode && this.selectedDesktopAppId === item.id) {
        Text('OK')
          .fontSize(9)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .padding({ left: 6, right: 6, top: 3, bottom: 3 })
          .backgroundColor(this.displayAccentColor)
          .borderRadius(8)
          .margin({ top: 4, right: 4 })
      }
    }
    .width('100%')
    .height('100%')
    .borderRadius(12)
    .border({
      width: (this.selectedDesktopAppId === item.id || this.desktopDragArmedAppId === item.id) ? 2 : 0,
      color: (this.selectedDesktopAppId === item.id || this.desktopDragArmedAppId === item.id) ? this.displayAccentColor : '#00000000'
    })
    .backgroundColor(this.selectedDesktopAppId === item.id || this.desktopDragArmedAppId === item.id ? '#273141' : '#00000000')
    .translate({
      x: this.draggingDesktopAppId === item.id ? this.desktopDragOffsetX : this.desktopPreviewOffsetX(item),
      y: this.draggingDesktopAppId === item.id ? this.desktopDragOffsetY : this.desktopPreviewOffsetY(item)
    })
    .scale(this.draggingDesktopAppId === item.id ? { x: 1.08, y: 1.08 } :
      (this.desktopDragArmedAppId === item.id ? { x: 1.04, y: 1.04 } :
        (this.desktopPreviewActive(item) ? { x: 0.96, y: 0.96 } : { x: 1, y: 1 })))
    .opacity(this.draggingDesktopAppId === item.id ? 0.9 : (this.desktopPreviewActive(item) ? 0.72 : 1))
    .zIndex(this.draggingDesktopAppId === item.id ? 20 : (this.desktopPreviewActive(item) ? 2 : 0))
    .onClick(() => {
      if (this.desktopSuppressClickAppId === item.id) {
        this.desktopSuppressClickAppId = '';
        return;
      }
      if (this.desktopEditMode) {
        this.selectedDesktopAppId = item.id;
        return;
      }
      this.launchAppKey(item.appKey);
    })
    .onTouch((event: TouchEvent) => {
      this.handleDesktopIconTouch(item, event);
    })
    .gesture(
      PanGesture({ fingers: 1, direction: PanDirection.All, distance: 1 })
        .onActionUpdate((event: GestureEvent) => {
          if (this.desktopEditMode || this.desktopIconLongPressArmed || this.draggingDesktopAppId === item.id) {
            if (this.draggingDesktopAppId !== item.id) {
              this.startDesktopIconDrag(item);
            }
            this.updateDesktopIconDrag(item, event);
            this.desktopSuppressClickAppId = item.id;
          }
        })
        .onActionEnd((event: GestureEvent) => {
          if (this.draggingDesktopAppId === item.id) {
            this.finishDesktopIconDrag(item, event);
            this.resetDesktopIconTouchState();
            this.desktopSuppressClickAppId = item.id;
          }
        })
        .onActionCancel(() => {
          if (this.draggingDesktopAppId === item.id) {
            this.cancelDesktopIconDrag();
          }
          this.resetDesktopIconTouchState();
        })
    )
  }

  @Builder
  private DesktopDragEdgeCue(direction: number, label: string) {
    Row({ space: 8 }) {
      Text(direction < 0 ? '<' : '>')
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
      Text(label)
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor('#FFFFFF')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .height(42)
    .padding({ left: 14, right: 14 })
    .borderRadius(21)
    .backgroundColor('#D84E8DF7')
    .shadow({ radius: 18, color: '#66000000', offsetX: 0, offsetY: 6 })
    .position({
      x: direction < 0 ? 12 : Math.max(12, this.desktopGridWidthVp - 132),
      y: Math.max(24, Math.round(this.desktopGridHeightVp * 0.44))
    })
  }

  @Builder
  private WidgetCard(item: DesktopWidgetModel) {
    Column() {
      Text(item.title)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#F7F7F8')
      Text(item.subtitle)
        .fontSize(13)
        .fontColor('#AAB2C0')
        .margin({ top: 8 })
      Text('Form migration target')
        .fontSize(12)
        .fontColor('#4E8DF7')
        .margin({ top: 18 })
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .height(item.spanY > 1 ? 154 : 84)
    .padding(18)
    .borderRadius(18)
    .backgroundColor('#1B2028')
    .border({ width: 1, color: '#2B3441' })
    .margin({ bottom: 16 })
  }

  @Builder
  private RightWidgetTile(item: DesktopWidgetModel) {
    Stack({ alignContent: Alignment.TopEnd }) {
      Column() {
        Row({ space: 10 }) {
          Stack() {
            Text(this.widgetGlyph(item))
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
          }
          .width(38)
          .height(38)
          .borderRadius(13)
          .backgroundColor(this.widgetAccent(item))

          Column() {
            Text(item.title)
              .fontSize(17)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })

            Text(item.subtitle)
              .fontSize(11)
              .fontColor('#DDE6F2')
              .opacity(0.86)
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ top: 3 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
        }
        .width('100%')

        Blank()
          .height(1)
          .width('100%')
          .backgroundColor('#2AFFFFFF')
          .margin({ top: 12, bottom: 10 })

        Text(this.widgetBodyText(item))
          .fontSize(12)
          .fontColor('#F6F8FB')
          .opacity(0.82)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')
      .height('100%')
      .padding(14)
      .justifyContent(FlexAlign.Start)

      if (this.rightWidgetEditMode && this.selectedRightWidgetId === item.id) {
        Row({ space: 6 }) {
          Text(this.isRightWidgetLocked(item) ? 'LOCK' : `${this.normalizeWidget(item).spanX} x ${this.normalizeWidget(item).spanY}`)
            .fontSize(9)
            .fontWeight(FontWeight.Bold)
            .fontColor('#101827')
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .backgroundColor('#EFFFFFFF')
            .borderRadius(10)

          Text('X')
            .fontSize(10)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .width(24)
            .height(24)
            .textAlign(TextAlign.Center)
            .backgroundColor('#AA991B1B')
            .borderRadius(12)
            .onClick(() => {
              this.removeSelectedRightWidget();
            })
        }
        .margin({ top: 8, right: 8 })
      }
    }
    .width('100%')
    .height('100%')
    .borderRadius(this.widgetCornerRadius(item))
    .backgroundColor('#5A101827')
    .border({
      width: this.selectedRightWidgetId === item.id || this.draggingRightWidgetId === item.id ? 2 : 1,
      color: this.selectedRightWidgetId === item.id || this.draggingRightWidgetId === item.id ? '#FFFFFFFF' : '#55FFFFFF'
    })
    .shadow({ radius: 18, color: '#55000000', offsetX: 0, offsetY: 6 })
    .opacity(this.widgetOpacity(item))
    .translate({
      x: this.draggingRightWidgetId === item.id ? this.rightWidgetDragOffsetX : 0,
      y: this.draggingRightWidgetId === item.id ? this.rightWidgetDragOffsetY : 0
    })
    .scale(this.draggingRightWidgetId === item.id ? { x: 1.03, y: 1.03 } :
      (this.selectedRightWidgetId === item.id ? { x: 1.01, y: 1.01 } : { x: 1, y: 1 }))
    .zIndex(this.draggingRightWidgetId === item.id ? 18 : 1)
    .onClick(() => {
      if (this.rightWidgetEditMode) {
        this.selectedRightWidgetId = item.id;
        this.showRightWidgetEditorPanel();
        return;
      }
      this.showDesktopStatus(item.title);
    })
    .gesture(
      GestureGroup(GestureMode.Parallel,
        LongPressGesture({ duration: 520, repeat: false })
          .onAction(() => {
            this.enterRightWidgetEditMode(item.id);
          }),
        PanGesture({ fingers: 1, direction: PanDirection.All, distance: 6 })
          .onActionUpdate((event: GestureEvent) => {
            if (!this.rightWidgetEditMode || this.isRightWidgetLocked(item)) {
              return;
            }
            if (this.draggingRightWidgetId !== item.id) {
              this.startRightWidgetDrag(item);
            }
            this.updateRightWidgetDrag(item, event.offsetX, event.offsetY);
          })
          .onActionEnd((event: GestureEvent) => {
            if (this.draggingRightWidgetId === item.id) {
              this.finishRightWidgetDrag(item, event.offsetX, event.offsetY);
            }
          })
          .onActionCancel(() => {
            if (this.draggingRightWidgetId === item.id) {
              this.cancelRightWidgetDrag();
            }
          })
      )
    )
  }

  @Builder
  private DesktopStatusToast() {
    Row() {
      Text(this.desktopStatusText)
        .fontSize(13)
        .fontColor('#FFFFFF')
    }
    .height(38)
    .padding({ left: 16, right: 16 })
    .backgroundColor('#0F1724')
    .borderRadius(19)
    .margin({ bottom: this.desktopStatusBottomMarginVp() })
  }

  @Builder
  private DesktopContextMenu() {
    Column() {
      Scroll() {
        Column({ space: this.desktopMenuPane === 'main' ? 0 : 10 }) {
          if (this.desktopMenuPane === 'settings') {
            this.DesktopSettingsSubMenu()
          } else {
            this.DesktopMainContextMenu()
          }
        }
      }
      .width('100%')
      .height('100%')
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Off)
    }
    .width(this.desktopContextMenuWidth())
    .height(this.desktopContextMenuHeight())
    .padding(5)
    .backgroundColor('#55FFFFFF')
    .borderRadius(16)
    .border({ width: 1, color: '#AAFFFFFF' })
    .shadow({ radius: 16, color: '#66000000', offsetX: 0, offsetY: 5 })
    .position({
      x: this.desktopMenuX(),
      y: this.desktopMenuY()
    })
  }

  @Builder
  private DesktopMainContextMenu() {
    this.DesktopMenuButton('刷新', 'Android: refresh', () => {
      this.desktopMenuVisible = false;
      this.refreshDesktopCatalog();
    })
    this.DesktopMenuButton('添加应用', 'Android: add app', () => {
      this.desktopMenuVisible = false;
      this.openAddDesktopAppPanel();
    })
    this.DesktopMenuButton('更改壁纸', 'Android: change wallpaper', () => {
      this.desktopMenuVisible = false;
      this.chooseDesktopWallpaper();
    })
    this.DesktopMenuButton('重置壁纸', 'Android: reset wallpaper', () => {
      this.desktopMenuVisible = false;
      this.resetDesktopWallpaper();
    })
    this.DesktopMenuButton('显示设置', 'Android: display settings', () => {
      this.desktopMenuVisible = false;
      this.openSystemDisplaySettings();
    })
    this.DesktopMenuButton('桌面设置 >', 'Android: IconSettingsDialogFragment', () => {
      this.desktopMenuPane = 'settings';
    })
    this.DesktopMenuButton('桌面布局编辑页', 'Android: desktop layout edit', () => {
      this.desktopMenuVisible = false;
      if (!this.desktopEditMode) {
        this.toggleDesktopEditMode();
      }
    })
    this.DesktopMenuButton('打开应用抽屉', 'Android: open app drawer', () => {
      this.desktopMenuVisible = false;
      this.openAppDrawer();
    })
    this.DesktopMenuButton('切换布局模式', 'Android: toggle layout', () => {
      this.desktopMenuVisible = false;
      this.toggleDesktopLayoutMode();
    })
    this.DesktopMenuButton('重置桌面', 'Android: reset desktop', () => {
      this.desktopMenuVisible = false;
      this.resetDesktopLayout();
    })
    this.DesktopMenuButton(this.currentPage === this.desktopHomePage ? '当前页已是主页' : '设为主页',
      'Android: set page as home', () => {
        this.desktopMenuVisible = false;
        this.setCurrentDesktopPageAsHome();
      })
    this.DesktopMenuButton('添加桌面页', 'Android: add desktop page', () => {
      this.desktopMenuVisible = false;
      this.addDesktopLayoutPage();
    })
    this.DesktopMenuButton('删除空白页', 'Android: delete empty page', () => {
      this.desktopMenuVisible = false;
      this.deleteCurrentDesktopLayoutPage();
    })
    this.DesktopMenuButton('添加右侧小组件', 'Android: add right widget', () => {
      this.desktopMenuVisible = false;
      this.openRightWidgetPicker(false);
    })
    this.DesktopMenuButton('编辑右侧面板', 'Android: edit right panel', () => {
      this.desktopMenuVisible = false;
      this.toggleRightWidgetEditMode();
    })
    this.DesktopMenuButton('SmartDock 设置', 'Android: main settings', () => {
      this.desktopMenuVisible = false;
      this.getUIContext().getRouter().pushUrl({ url: 'pages/Settings' });
    })
    this.DesktopMenuButton('锁定方向', 'Android: lock orientation', () => {
      this.desktopMenuVisible = false;
      this.toggleOrientationLock();
    })
  }

  @Builder
  private DesktopSettingsSubMenu() {
    this.DesktopMenuButton('< 桌面设置', 'Back', () => {
      this.desktopMenuPane = 'main';
    })

    this.DesktopSettingsSectionTitle('图标包')
    Row({ space: 8 }) {
      this.DesktopMenuSettingChip('系统图标', true, () => {
        this.showDesktopStatus('已使用系统图标');
      })
      this.DesktopMenuSettingChip('更多', false, () => {
        this.showDesktopStatus('图标包适配待接入');
      })
    }
    .height(36)

    this.DesktopSettingsSectionTitle('图标大小')
    Scroll() {
      Row({ space: 8 }) {
        this.DesktopMenuSettingChip('紧凑', Math.round(this.desktopIconSizeVp) <= 48, () => {
          this.setDesktopIconSizePreset(48, '紧凑');
        })
        this.DesktopMenuSettingChip('偏小', Math.round(this.desktopIconSizeVp) === 56, () => {
          this.setDesktopIconSizePreset(56, '偏小');
        })
        this.DesktopMenuSettingChip('标准', Math.round(this.desktopIconSizeVp) === 64, () => {
          this.setDesktopIconSizePreset(64, '标准');
        })
        this.DesktopMenuSettingChip('偏大', Math.round(this.desktopIconSizeVp) === 72, () => {
          this.setDesktopIconSizePreset(72, '偏大');
        })
        this.DesktopMenuSettingChip('宽松', Math.round(this.desktopIconSizeVp) >= 80, () => {
          this.setDesktopIconSizePreset(80, '宽松');
        })
      }
    }
    .height(38)
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)

    this.DesktopSettingsSectionTitle('图标间距')
    Row({ space: 8 }) {
      this.DesktopMenuSettingChip('紧凑', this.desktopGridGap() <= 6, () => {
        this.showDesktopStatus('图标间距跟随当前网格密度');
      })
      this.DesktopMenuSettingChip('标准', this.desktopGridGap() === 8 || this.desktopGridGap() === 18, () => {
        this.showDesktopStatus('图标间距跟随当前网格密度');
      })
      this.DesktopMenuSettingChip('宽松', false, () => {
        this.showDesktopStatus('图标间距跟随当前网格密度');
      })
    }
    .height(36)

    this.DesktopSettingsSectionTitle('桌面网格')
    this.DesktopMenuGridOptionRow('列数', this.desktopColumnOptionValues(), this.effectiveDesktopColumns(), (value: number) => {
      this.setDesktopGridColumns(value);
    })
    this.DesktopMenuGridOptionRow('行数', this.desktopRowOptionValues(), this.effectiveDesktopRows(), (value: number) => {
      this.setDesktopGridRows(value);
    })

    this.DesktopSettingsSectionTitle('标签字号')
    Row({ space: 8 }) {
      this.DesktopMenuSettingChip('紧凑', Math.round(this.desktopLabelSizeSp) <= 12, () => {
        this.setDesktopLabelSizePreset(12, '紧凑');
      })
      this.DesktopMenuSettingChip('标准', Math.round(this.desktopLabelSizeSp) === 14, () => {
        this.setDesktopLabelSizePreset(14, '标准');
      })
      this.DesktopMenuSettingChip('偏大', Math.round(this.desktopLabelSizeSp) === 16, () => {
        this.setDesktopLabelSizePreset(16, '偏大');
      })
      this.DesktopMenuSettingChip('大', Math.round(this.desktopLabelSizeSp) >= 18, () => {
        this.setDesktopLabelSizePreset(18, '大');
      })
    }
    .height(36)
  }

  @Builder
  private DesktopAppContextMenu() {
    if (this.desktopAppMenuItem() !== undefined) {
      Column() {
        if (this.desktopAppMenuPane === 'open_as') {
          this.DesktopMenuButton('< 打开方式', 'Back', () => {
            this.desktopAppMenuPane = 'main';
          })
          this.DesktopAppLaunchModeButton('标准', LaunchMode.Standard)
          this.DesktopAppLaunchModeButton('最大化', LaunchMode.Maximized)
          this.DesktopAppLaunchModeButton('竖屏', LaunchMode.Portrait)
          this.DesktopAppLaunchModeButton('全屏', LaunchMode.Fullscreen)
        } else {
          this.DesktopMenuButton('管理', 'Android: app details settings', () => {
            const item = this.desktopAppMenuItem();
            this.desktopAppMenuVisible = false;
            if (item !== undefined) {
              const app = this.appForKey(item.appKey);
              if (app !== undefined) {
                this.openApplicationDetails(app);
              }
            }
          })
          this.DesktopMenuButton('打开方式 >', 'Android: open as submenu', () => {
            this.desktopAppMenuPane = 'open_as';
          })
          this.DesktopMenuButton('添加到 Dock', '把这个应用固定到平板 Dock。', () => {
            const item = this.desktopAppMenuItem();
            this.desktopAppMenuVisible = false;
            if (item !== undefined) {
              this.addDesktopAppKeyToDock(item.appKey);
            }
          })
          this.DesktopMenuButton('编辑桌面布局', '打开安卓同款平板桌面布局编辑。', () => {
            const item = this.desktopAppMenuItem();
            this.desktopAppMenuVisible = false;
            if (item !== undefined) {
              this.selectedDesktopAppId = item.id;
            }
            if (!this.desktopEditMode) {
              this.toggleDesktopEditMode();
            }
          })
          this.DesktopMenuButton('从桌面移除', '从当前桌面网格移除这个图标。', () => {
            const item = this.desktopAppMenuItem();
            this.desktopAppMenuVisible = false;
            if (item !== undefined) {
              this.selectedDesktopAppId = item.id;
              this.removeSelectedDesktopApp();
            }
          })
        }
      }
      .width(this.actionMenuWidth())
      .padding(5)
      .backgroundColor('#55FFFFFF')
      .borderRadius(16)
      .border({ width: 1, color: '#AAFFFFFF' })
      .shadow({ radius: 16, color: '#66000000', offsetX: 0, offsetY: 5 })
      .position({
        x: this.desktopAppMenuX(),
        y: this.desktopAppMenuY()
      })
    }
  }

  @Builder
  private DockAppContextMenu() {
    if (this.dockAppMenuItem() !== undefined) {
      Column() {
        if (this.dockAppMenuPane === 'open_as') {
          this.DesktopMenuButton('< 打开方式', 'Back', () => {
            this.dockAppMenuPane = 'main';
          })
          this.DockAppLaunchModeButton('标准', LaunchMode.Standard)
          this.DockAppLaunchModeButton('最大化', LaunchMode.Maximized)
          this.DockAppLaunchModeButton('竖屏', LaunchMode.Portrait)
          this.DockAppLaunchModeButton('全屏', LaunchMode.Fullscreen)
        } else {
          this.DesktopMenuButton('管理', 'Android: app details settings', () => {
            const app = this.dockAppMenuItem();
            this.dockAppMenuVisible = false;
            if (app !== undefined) {
              this.openApplicationDetails(app);
            }
          })
          this.DesktopMenuButton('打开方式 >', 'Android: open as submenu', () => {
            this.dockAppMenuPane = 'open_as';
          })
          this.DesktopMenuButton('添加到桌面', '把这个应用放到当前桌面页。', () => {
            const app = this.dockAppMenuItem();
            this.dockAppMenuVisible = false;
            if (app !== undefined) {
              this.addAppToDesktop(app);
            }
          })
          this.DesktopMenuButton('从 Dock 移除', '从平板 Dock 取消固定这个应用。', () => {
            const app = this.dockAppMenuItem();
            this.dockAppMenuVisible = false;
            if (app !== undefined) {
              this.removeDockApp(app.id);
            }
          })
        }
      }
      .width(this.actionMenuWidth())
      .padding(5)
      .backgroundColor('#55FFFFFF')
      .borderRadius(16)
      .border({ width: 1, color: '#AAFFFFFF' })
      .shadow({ radius: 16, color: '#66000000', offsetX: 0, offsetY: 5 })
      .position({
        x: this.dockAppMenuX(),
        y: this.dockAppMenuY()
      })
    }
  }

  @Builder
  private DesktopAppLaunchModeButton(title: string, mode: LaunchMode) {
    this.DesktopMenuButton(title, 'Android: launch mode', () => {
      const item = this.desktopAppMenuItem();
      this.desktopAppMenuVisible = false;
      if (item !== undefined) {
        const app = this.appForKey(item.appKey);
        if (app !== undefined) {
          this.launchAppWithMode(app, mode);
        }
      }
    })
  }

  @Builder
  private DockAppLaunchModeButton(title: string, mode: LaunchMode) {
    this.DesktopMenuButton(title, 'Android: launch mode', () => {
      const app = this.dockAppMenuItem();
      this.dockAppMenuVisible = false;
      if (app !== undefined) {
        this.launchAppWithMode(app, mode);
      }
    })
  }

  @Builder
  private DesktopMenuButton(title: string, subtitle: string, action: () => void) {
    Row({ space: 8 }) {
      Stack() {
        Text(this.menuActionGlyph(title))
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
      }
      .width(30)
      .height(30)
      .borderRadius(15)
      .backgroundColor('#80FFFFFF')

      Text(title)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor('#FFFFFFFF')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .layoutWeight(1)
    }
    .width('100%')
    .height(42)
    .padding({ left: 8, right: 8 })
    .borderRadius(10)
    .onClick(action)
  }

  @Builder
  private DesktopSettingsSectionTitle(title: string) {
    Text(title)
      .fontSize(13)
      .fontWeight(FontWeight.Bold)
      .fontColor('#EFFFFFFF')
      .height(24)
      .padding({ left: 8, right: 8 })
      .textAlign(TextAlign.Start)
      .width('100%')
  }

  @Builder
  private DesktopMenuSettingChip(label: string, selected: boolean, action: () => void) {
    Button(label)
      .height(32)
      .padding({ left: 12, right: 12 })
      .fontSize(13)
      .fontWeight(selected ? FontWeight.Bold : FontWeight.Regular)
      .fontColor(selected ? '#18202B' : '#FFFFFFFF')
      .backgroundColor(selected ? '#E8FFFFFF' : '#44FFFFFF')
      .borderRadius(16)
      .border({ width: selected ? 0 : 1, color: '#66FFFFFF' })
      .onClick(action)
  }

  @Builder
  private DesktopMenuGridOptionRow(
    title: string,
    values: number[],
    currentValue: number,
    action: (value: number) => void
  ) {
    Row({ space: 8 }) {
      Text(title)
        .fontSize(13)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFFFF')
        .width(42)
        .textAlign(TextAlign.Center)
      Scroll() {
        Row({ space: 8 }) {
          ForEach(values, (value: number) => {
            this.DesktopMenuSettingChip(value.toString(), value === currentValue, () => {
              action(value);
            })
          }, (value: number) => value.toString())
        }
      }
      .layoutWeight(1)
      .height(34)
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
    }
    .height(38)
  }

  private menuActionGlyph(title: string): string {
    const lower = title.toLowerCase();
    if (title.indexOf('刷新') >= 0 || lower.indexOf('refresh') >= 0) {
      return '刷';
    }
    if (title.indexOf('壁纸') >= 0 || lower.indexOf('wallpaper') >= 0) {
      return '壁';
    }
    if (title.indexOf('显示') >= 0 || lower.indexOf('display') >= 0) {
      return '显';
    }
    if (title.indexOf('设置') >= 0 || lower.indexOf('settings') >= 0) {
      return '设';
    }
    if (title.indexOf('Dock') >= 0 || lower.indexOf('dock') >= 0) {
      return 'D';
    }
    if (title.indexOf('布局') >= 0 || lower.indexOf('layout') >= 0) {
      return '布';
    }
    if (title.indexOf('组件') >= 0 || lower.indexOf('widget') >= 0) {
      return '组';
    }
    if (title.indexOf('抽屉') >= 0 || lower.indexOf('drawer') >= 0) {
      return '抽';
    }
    if (title.indexOf('锁定') >= 0 || lower.indexOf('lock') >= 0) {
      return '锁';
    }
    if (title.indexOf('返回') >= 0 || title.indexOf('<') >= 0) {
      return '<';
    }
    if (lower.indexOf('delete') >= 0 || lower.indexOf('remove') >= 0 || title.indexOf('移除') >= 0) {
      return '删';
    }
    if (title.length === 0) {
      return '*';
    }
    return title.substring(0, 1).toUpperCase();
  }

  @Builder
  private AddDesktopAppPanel() {
    Column() {
      Row() {
        Text('Add to desktop')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#F7F7F8')
          .layoutWeight(1)
        Button('关闭')
          .height(30)
          .fontSize(12)
          .backgroundColor('#2B3038')
          .fontColor('#F7F7F8')
          .onClick(() => {
            this.addDesktopAppPanelVisible = false;
          })
      }
      .margin({ bottom: 12 })

      if (this.availableDesktopApps().length === 0) {
        Text('All catalog apps are already on the desktop.')
          .fontSize(13)
          .fontColor('#AAB2C0')
          .width('100%')
          .textAlign(TextAlign.Center)
          .padding({ top: 30, bottom: 30 })
      } else {
        Scroll() {
          Grid() {
            ForEach(this.availableDesktopApps(), (app: DockAppModel) => {
              GridItem() {
                this.AddDesktopAppTile(app)
              }
            }, (app: DockAppModel) => app.id)
          }
          .columnsTemplate('1fr 1fr 1fr')
          .columnsGap(10)
          .rowsGap(10)
        }
        .height(370)
      }
    }
    .width('88%')
    .padding(16)
    .backgroundColor('#151B25')
    .borderRadius(16)
    .border({ width: 1, color: '#303A48' })
    .margin({ bottom: this.desktopDockEnabled && this.dockVisible ? 122 : 28 })
  }

  @Builder
  private AddDesktopAppTile(app: DockAppModel) {
    Column() {
      Stack() {
        Text(this.initials(app.name))
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
      }
      .width(44)
      .height(44)
      .borderRadius(14)
      .backgroundColor(app.accent)

      Text(app.name)
        .fontSize(12)
        .fontColor('#F7F7F8')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .margin({ top: 8 })
    }
    .height(92)
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#202733')
    .borderRadius(10)
    .onClick(() => {
      this.addAppToDesktop(app);
      this.addDesktopAppPanelVisible = false;
    })
  }

  @Builder
  private RightWidgetPickerPanel() {
    Column() {
      Row() {
        Column() {
          Text('添加右侧小组件')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#F7F7F8')
          Text('SmartDock 原生卡片，后续可替换为 Harmony Form')
            .fontSize(12)
            .fontColor('#AAB2C0')
            .margin({ top: 3 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Button('关闭')
          .height(30)
          .fontSize(12)
          .backgroundColor('#2B3038')
          .fontColor('#F7F7F8')
          .onClick(() => {
            this.addRightWidgetPanelVisible = false;
          })
      }
      .margin({ bottom: 12 })

      Grid() {
        ForEach(RIGHT_WIDGET_PROVIDER_MODELS, (provider: RightWidgetProviderModel) => {
          GridItem() {
            this.RightWidgetProviderTile(provider)
          }
        }, (provider: RightWidgetProviderModel) => provider.id)
      }
      .columnsTemplate(this.rightWidgetPickerColumnsTemplate())
      .columnsGap(10)
      .rowsGap(10)
      .height(240)
    }
    .width(this.rightWidgetPanelWidth())
    .padding(16)
    .backgroundColor('#151B25')
    .borderRadius(18)
    .border({ width: 1, color: '#55FFFFFF' })
    .shadow({ radius: 18, color: '#66000000', offsetX: 0, offsetY: 8 })
    .margin({ bottom: this.rightWidgetPanelBottomMarginVp() })
    .alignSelf(ItemAlign.Center)
  }

  @Builder
  private RightWidgetProviderTile(provider: RightWidgetProviderModel) {
    Column() {
      Stack() {
        Text(provider.title.substring(0, 1))
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
      }
      .width(46)
      .height(46)
      .borderRadius(14)
      .backgroundColor(provider.accent)

      Text(provider.title)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor('#F7F7F8')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .margin({ top: 8 })

      Text(`${provider.spanX} x ${provider.spanY}`)
        .fontSize(11)
        .fontColor('#AAB2C0')
        .margin({ top: 4 })
    }
    .height(116)
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#202733')
    .borderRadius(12)
    .onClick(() => {
      this.addRightWidget(provider);
    })
  }

  @Builder
  private RightWidgetEditorPanel() {
    Column({ space: 12 }) {
      Row({ space: 12 }) {
        Column() {
          Text(this.selectedRightWidget() === undefined ? '小组件编辑器' : `已选中 ${this.selectedRightWidgetSpanLabel()}`)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          Text(this.selectedRightWidget() === undefined ? '添加一个小组件，或点选已有卡片。' : this.selectedRightWidgetHint())
            .fontSize(12)
            .fontColor('#DDE6F2')
            .opacity(0.82)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Button('添加小组件')
          .height(36)
          .fontSize(13)
          .backgroundColor(this.displayAccentColor)
          .fontColor('#FFFFFF')
          .onClick(() => {
            this.openRightWidgetPicker(true);
          })

        Button('完成')
          .width(70)
          .height(36)
          .fontSize(13)
          .backgroundColor('#44FFFFFF')
          .fontColor('#FFFFFF')
          .onClick(() => {
            this.finishRightWidgetEditMode();
          })
      }
      .height(48)

      if (this.selectedRightWidget() !== undefined) {
        this.RightWidgetEditorSelectedControls(this.selectedRightWidget()!)
      } else {
        Text('请选择一个小组件')
          .fontSize(13)
          .fontColor('#DDE6F2')
          .opacity(0.72)
          .width('100%')
          .height(56)
          .textAlign(TextAlign.Center)
      }
    }
    .width(this.desktopEditPanelWidth())
    .height(RIGHT_WIDGET_EDITOR_PANEL_HEIGHT_VP)
    .padding({ left: 18, right: 18, top: 14, bottom: 14 })
    .backgroundColor('#00000000')
    .borderRadius(22)
    .border({ width: 1, color: '#99FFFFFF' })
    .margin({ bottom: this.rightWidgetPanelBottomMarginVp() })
    .alignSelf(ItemAlign.Center)
  }

  @Builder
  private RightWidgetEditorCollapsedHandle() {
    Row({ space: 10 }) {
      Text(this.selectedRightWidget() === undefined ? '小组件编辑器' : this.selectedRightWidgetSpanLabel())
        .fontSize(13)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .layoutWeight(1)

      Button('展开')
        .height(32)
        .width(68)
        .fontSize(12)
        .backgroundColor(this.displayAccentColor)
        .fontColor('#FFFFFF')
        .onClick(() => {
          this.showRightWidgetEditorPanel();
        })
    }
    .width(this.rightWidgetEditorCollapsedWidth())
    .height(52)
    .padding({ left: 16, right: 12 })
    .backgroundColor('#66101827')
    .borderRadius(26)
    .border({ width: 1, color: '#88FFFFFF' })
    .shadow({ radius: 14, color: '#66000000', offsetX: 0, offsetY: 5 })
    .margin({ bottom: this.rightWidgetPanelBottomMarginVp() })
    .alignSelf(ItemAlign.Center)
    .onClick(() => {
      this.showRightWidgetEditorPanel();
    })
  }

  @Builder
  private RightWidgetEditorSelectedControls(selected: DesktopWidgetModel) {
    Column({ space: 10 }) {
      Row({ space: 12 }) {
        Text(`透明度 ${Math.round(this.widgetOpacity(selected) * 100)}%`)
          .fontSize(13)
          .fontColor('#FFFFFF')
          .width(92)

        Slider({ value: Math.round(this.widgetOpacity(selected) * 100), min: 20, max: 100, step: 5 })
          .layoutWeight(1)
          .selectedColor(this.displayAccentColor)
          .trackColor('#44FFFFFF')
          .blockColor('#FFFFFFFF')
          .onChange((value: number, _mode: SliderChangeMode) => {
            this.setSelectedRightWidgetOpacity(value / 100);
          })

        Text(`圆角 ${this.widgetCornerRadius(selected)}vp`)
          .fontSize(13)
          .fontColor('#FFFFFF')
          .width(92)

        Slider({ value: this.widgetCornerRadius(selected), min: 0, max: 36, step: 2 })
          .layoutWeight(1)
          .selectedColor(this.displayAccentColor)
          .trackColor('#44FFFFFF')
          .blockColor('#FFFFFFFF')
          .onChange((value: number, _mode: SliderChangeMode) => {
            this.setSelectedRightWidgetCorner(Math.round(value));
          })
      }
      .height(44)

      Row({ space: 10 }) {
        Text('尺寸预设')
          .fontSize(13)
          .fontColor('#FFFFFF')
          .width(72)
        this.RightWidgetPresetChip('2 x 2', selected, 2, 2)
        this.RightWidgetPresetChip('4 x 2', selected, 4, 2)
        this.RightWidgetPresetChip('6 x 2', selected, 6, 2)
        this.RightWidgetPresetChip('2 x 4', selected, 2, 4)
        this.RightWidgetPresetChip('4 x 4', selected, 4, 4)
      }
      .height(40)

      Row({ space: 10 }) {
        Button(this.isRightWidgetLocked(selected) ? '解除锁定' : '锁定位置')
          .height(38)
          .layoutWeight(1)
          .fontSize(13)
          .backgroundColor(this.isRightWidgetLocked(selected) ? this.displayAccentColor : '#44FFFFFF')
          .fontColor('#FFFFFF')
          .onClick(() => {
            this.toggleSelectedRightWidgetLock();
          })

        Button('恢复默认尺寸')
          .height(38)
          .layoutWeight(1)
          .fontSize(13)
          .backgroundColor('#44FFFFFF')
          .fontColor('#FFFFFF')
          .enabled(!this.isRightWidgetLocked(selected))
          .onClick(() => {
            this.resetSelectedRightWidgetSize();
          })

        Button('移除')
          .height(38)
          .layoutWeight(1)
          .fontSize(13)
          .backgroundColor('#9A1D1D')
          .fontColor('#FFFFFF')
          .onClick(() => {
            this.removeSelectedRightWidget();
          })
      }
      .height(40)
    }
  }

  @Builder
  private RightWidgetPresetChip(label: string, selected: DesktopWidgetModel, spanX: number, spanY: number) {
    Text(label)
      .fontSize(12)
      .fontWeight(this.normalizeWidget(selected).spanX === spanX && this.normalizeWidget(selected).spanY === spanY ? FontWeight.Bold : FontWeight.Medium)
      .fontColor('#FFFFFF')
      .textAlign(TextAlign.Center)
      .height(34)
      .padding({ left: 12, right: 12 })
      .backgroundColor(this.normalizeWidget(selected).spanX === spanX && this.normalizeWidget(selected).spanY === spanY ? this.displayAccentColor : '#44FFFFFF')
      .borderRadius(17)
      .opacity(this.isRightWidgetLocked(selected) ? 0.5 : 1)
      .onClick(() => {
        this.applySelectedRightWidgetPreset(spanX, spanY);
      })
  }

  @Builder
  private DesktopEditPanel() {
    Column({ space: 12 }) {
      Row({ space: 12 }) {
        Text(this.desktopEditCategoryTitle())
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .height(42)
          .textAlign(TextAlign.Center)

        Scroll() {
          Row({ space: 8 }) {
            this.DesktopEditOptionChips()
          }
          .height('100%')
        }
        .layoutWeight(1)
        .height(42)
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)

        Button('完成')
          .width(76)
          .height(36)
          .fontSize(13)
          .backgroundColor(this.displayAccentColor)
          .fontColor('#FFFFFF')
          .onClick(() => {
            this.finishDesktopEditMode();
          })
      }
      .height(48)

      Row({ space: 12 }) {
        Text('桌面布局编辑:')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .height(48)
          .textAlign(TextAlign.Center)

        Scroll() {
          Row({ space: 10 }) {
            this.DesktopEditCategoryButton('icon_pack', '图标包', 96)
            this.DesktopEditCategoryButton('icon_size', '图标大小', 96)
            this.DesktopEditCategoryButton('grid', '桌面网格', 126)
            this.DesktopEditCategoryButton('font_size', '字体大小', 96)
            this.DesktopEditCategoryButton('pages', '页面', 96)
            this.DesktopEditCategoryButton('layout', '布局', 96)
          }
          .height('100%')
        }
        .layoutWeight(1)
        .height(48)
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
      }
      .height(48)
    }
    .width(this.desktopEditPanelWidth())
    .height(DESKTOP_LAYOUT_EDIT_PANEL_HEIGHT_VP)
    .padding({ left: 18, right: 18, top: 14, bottom: 14 })
    .backgroundColor('#00000000')
    .borderRadius(22)
    .border({ width: 1, color: '#99FFFFFF' })
    .margin({ bottom: this.desktopEditPanelBottomMarginVp() })
    .alignSelf(ItemAlign.Center)
  }

  @Builder
  private DesktopEditOptionChips() {
    if (this.desktopEditCategory === 'icon_pack') {
      this.DesktopEditChip('系统图标', true, () => {
        this.showDesktopStatus('已使用系统图标');
      })
      this.DesktopEditChip('更多', false, () => {
        this.showDesktopStatus('图标包适配待接入');
      })
    } else if (this.desktopEditCategory === 'grid') {
      this.DesktopEditGridOptionGroup('列数', this.desktopColumnOptionValues(), this.effectiveDesktopColumns(), (value: number) => {
        this.setDesktopGridColumns(value);
      })
      this.DesktopEditGridOptionGroup('行数', this.desktopRowOptionValues(), this.effectiveDesktopRows(), (value: number) => {
        this.setDesktopGridRows(value);
      })
    } else if (this.desktopEditCategory === 'font_size') {
      this.DesktopEditChip('紧凑', Math.round(this.desktopLabelSizeSp) <= 12, () => {
        this.setDesktopLabelSizePreset(12, '紧凑');
      })
      this.DesktopEditChip('标准', Math.round(this.desktopLabelSizeSp) === 14, () => {
        this.setDesktopLabelSizePreset(14, '标准');
      })
      this.DesktopEditChip('偏大', Math.round(this.desktopLabelSizeSp) === 16, () => {
        this.setDesktopLabelSizePreset(16, '偏大');
      })
      this.DesktopEditChip('大', Math.round(this.desktopLabelSizeSp) >= 18, () => {
        this.setDesktopLabelSizePreset(18, '大');
      })
    } else if (this.desktopEditCategory === 'pages') {
      this.DesktopEditChip(this.currentPage === this.desktopHomePage ? '当前主页' : '设为主页',
        this.currentPage === this.desktopHomePage, () => {
          this.setCurrentDesktopPageAsHome();
        })
      this.DesktopEditChip('添加页面', false, () => {
        this.addDesktopLayoutPage();
      }, true)
      this.DesktopEditChip('删除页面', false, () => {
        this.deleteCurrentDesktopLayoutPage();
      })
    } else if (this.desktopEditCategory === 'layout') {
      this.DesktopEditChip('网格对齐', true, () => {
        this.showDesktopStatus('已使用网格对齐');
      })
      this.DesktopEditChip('整理图标', false, () => {
        this.compactDesktopLayout();
      })
      this.DesktopEditChip('移到上一页', false, () => {
        this.moveSelectedDesktopAppToPage(-1);
      })
      this.DesktopEditChip('移到下一页', false, () => {
        this.moveSelectedDesktopAppToPage(1);
      })
      this.DesktopEditChip('移除图标', false, () => {
        this.removeSelectedDesktopApp();
      })
    } else {
      this.DesktopEditChip('紧凑', Math.round(this.desktopIconSizeVp) <= 48, () => {
        this.setDesktopIconSizePreset(48, '紧凑');
      })
      this.DesktopEditChip('偏小', Math.round(this.desktopIconSizeVp) === 56, () => {
        this.setDesktopIconSizePreset(56, '偏小');
      })
      this.DesktopEditChip('标准', Math.round(this.desktopIconSizeVp) === 64, () => {
        this.setDesktopIconSizePreset(64, '标准');
      })
      this.DesktopEditChip('偏大', Math.round(this.desktopIconSizeVp) === 72, () => {
        this.setDesktopIconSizePreset(72, '偏大');
      })
      this.DesktopEditChip('宽松', Math.round(this.desktopIconSizeVp) >= 80, () => {
        this.setDesktopIconSizePreset(80, '宽松');
      })
    }
  }

  @Builder
  private DesktopEditGridOptionGroup(title: string, values: number[], currentValue: number, action: (value: number) => void) {
    Row({ space: 6 }) {
      Text(title)
        .fontSize(13)
        .fontWeight(FontWeight.Bold)
        .fontColor('#E6FFFFFF')
        .height(36)
        .textAlign(TextAlign.Center)
      ForEach(values, (value: number) => {
        this.DesktopEditChip(value.toString(), value === currentValue, () => {
          action(value);
        }, false, 42)
      }, (value: number) => value.toString())
    }
    .height(42)
    .padding({ left: 10, right: 8 })
    .backgroundColor('#46FFFFFF')
    .borderRadius(19)
    .margin({ right: 10 })
  }

  @Builder
  private DesktopEditCategoryButton(category: string, label: string, minWidth: number) {
    Button(label)
      .height(48)
      .width(minWidth)
      .fontSize(15)
      .fontWeight(this.desktopEditCategory === category ? FontWeight.Bold : FontWeight.Regular)
      .fontColor(this.desktopEditCategory === category ? '#161C26' : '#FFFFFF')
      .backgroundColor(this.desktopEditCategory === category ? '#EBFFFFFF' : '#44FFFFFF')
      .borderRadius(18)
      .border({ width: this.desktopEditCategory === category ? 0 : 1, color: '#38FFFFFF' })
      .onClick(() => {
        this.desktopEditCategory = category;
      })
  }

  @Builder
  private DesktopEditChip(
    label: string,
    selected: boolean,
    action: () => void,
    accent: boolean = false,
    minWidth: number = 72
  ) {
    Button(label)
      .height(36)
      .width(minWidth)
      .padding({ left: 14, right: 14 })
      .fontSize(13)
      .fontWeight(selected || accent ? FontWeight.Bold : FontWeight.Regular)
      .fontColor(selected || accent ? '#161C26' : '#FFFFFF')
      .backgroundColor(selected || accent ? '#EBFFFFFF' : '#56FFFFFF')
      .borderRadius(18)
      .border({ width: selected || accent ? 0 : 1, color: '#40FFFFFF' })
      .onClick(action)
  }

  @Builder
  private Dock() {
    Scroll() {
      Row({ space: 8 }) {
        if (this.enableNavApps) {
          this.DockAction('Apps', 60, 48, () => {
            if (this.appDrawerVisible) {
              this.closeAppDrawer();
            } else {
              this.recentTasksVisible = false;
              this.notificationPanelVisible = false;
              this.openAppDrawer();
            }
          })
        }

        if (this.enableNavBack) {
          this.DockAction('Back', 54, 46, () => {
            this.closeAppDrawer();
            this.recentTasksVisible = false;
            this.notificationPanelVisible = false;
          })
        }

        ForEach(this.visibleDockApps(), (app: DockAppModel) => {
          Column() {
            Stack() {
              Text(this.initials(app.name))
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')
            }
            .width(this.dockAppIconSizeVp())
            .height(this.dockAppIconSizeVp())
            .borderRadius(Math.max(10, Math.round(this.dockAppIconSizeVp() / 3)))
            .backgroundColor(app.accent)

            if (app.running) {
              Blank()
                .width(22)
                .height(3)
                .borderRadius(2)
                .backgroundColor(this.displayAccentColor)
                .margin({ top: 5 })
            }
          }
          .width(this.dockAppItemSizeVp())
          .height(this.dockAppItemHeightVp())
          .justifyContent(FlexAlign.Center)
          .translate({
            x: this.draggingDockAppId === app.id ? this.dockDragOffsetX : 0,
            y: this.draggingDockAppId === app.id ? this.dockDragOffsetY : 0
          })
          .scale(this.draggingDockAppId === app.id ? { x: 1.08, y: 1.08 } :
            (this.dockDragArmedAppId === app.id ? { x: 1.04, y: 1.04 } : { x: 1, y: 1 }))
          .opacity(this.draggingDockAppId === app.id ? 0.9 : 1)
          .zIndex(this.draggingDockAppId === app.id ? 30 : 0)
          .onClick(() => {
            if (this.dockSuppressClickAppId === app.id) {
              this.dockSuppressClickAppId = '';
              return;
            }
            this.launchApp(app);
          })
          .onTouch((event: TouchEvent) => {
            this.handleDockIconTouch(app, event);
          })
          .gesture(
            PanGesture({ fingers: 1, direction: PanDirection.All, distance: 1 })
              .onActionUpdate((event: GestureEvent) => {
                if (this.dockIconLongPressArmed || this.draggingDockAppId === app.id) {
                  if (this.draggingDockAppId !== app.id) {
                    this.startDockIconDrag(app);
                  }
                  this.updateDockIconDragFromOffset(app, event.offsetX, event.offsetY);
                  this.dockSuppressClickAppId = app.id;
                }
              })
              .onActionEnd((event: GestureEvent) => {
                if (this.draggingDockAppId === app.id) {
                  this.finishDockIconDragFromOffset(app, event.offsetX, event.offsetY);
                  this.resetDockIconTouchState();
                  this.dockSuppressClickAppId = app.id;
                }
              })
              .onActionCancel(() => {
                this.resetDockIconTouchState();
              })
          )
        }, (app: DockAppModel) => app.id)

        if (this.enableQuickNotifications) {
          this.DockChipAction('Notif', () => {
            this.closeAppDrawer();
            this.recentTasksVisible = false;
            this.notificationPanelVisible = this.enableNotificationPanel ? !this.notificationPanelVisible : false;
          }, this.notificationPanelVisible)
        }

        if (this.enableQuickWifi) {
          this.DockChipAction('Wi-Fi', () => {
            this.closeAppDrawer();
            this.recentTasksVisible = false;
            this.notificationPanelVisible = this.enableNotificationPanel ? !this.notificationPanelVisible : false;
          }, this.notificationPanelVisible)
        }

        if (this.enableQuickBluetooth) {
          this.DockChip('BT')
        }

        if (this.enableQuickVolume) {
          this.DockChipAction('Vol', () => {
            this.closeAppDrawer();
            this.recentTasksVisible = false;
            this.notificationPanelVisible = this.enableNotificationPanel ? !this.notificationPanelVisible : false;
          }, this.notificationPanelVisible)
        }

        if (this.enableQuickBattery) {
          this.DockChip(this.showBatteryLevel ? '100%' : 'Bat')
        }

        if (this.enableQuickDate) {
          this.DockChip(this.dockTimeLabel())
        }

        if (this.enableQuickPin) {
          this.DockChip('Pin')
        }

        if (this.enableNavRecents) {
          this.DockChipAction('Recent', () => {
            this.closeAppDrawer();
            this.notificationPanelVisible = false;
            this.recentTasksVisible = !this.recentTasksVisible;
          }, this.recentTasksVisible)
        }

        if (this.enableNavAssist) {
          this.DockChip('Assist')
        }

        if (this.enableNavHome) {
          this.DockAction('Home', 60, 48, () => {
            this.goToDesktopPageAndPersist(this.desktopHomePage);
            this.appDrawerVisible = false;
            this.recentTasksVisible = false;
            this.notificationPanelVisible = false;
            this.dockVisible = false;
          })
        }
      }
      .height('100%')
      .padding({ left: this.dockHorizontalPaddingVp(), right: this.dockHorizontalPaddingVp() })
      .justifyContent(FlexAlign.Start)
    }
    .width(this.dockSurfaceWidth())
    .height(this.dockSurfaceHeightVp())
    .margin({ bottom: this.dockSurfaceBottomMarginVp() })
    .borderRadius(Math.max(18, Math.round(this.dockSurfaceHeightVp() / 2.4)))
    .backgroundColor(this.desktopDragOverDock ? '#1F2B3D' : '#171C24')
    .border({ width: this.desktopDragOverDock ? 2 : 1, color: this.desktopDragOverDock ? this.displayAccentColor : '#303847' })
    .scale(this.desktopDragOverDock ? { x: 1.03, y: 1.03 } : { x: 1, y: 1 })
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
  }

  @Builder
  private DockAction(label: string, width: number, height: number, action: () => void) {
    Stack() {
      Text(label)
        .fontSize(12)
        .fontColor('#F7F7F8')
        .maxLines(1)
        .textAlign(TextAlign.Center)
    }
    .width(this.desktopLayoutMode === SmartDockLayoutMode.Tablet ? Math.max(46, Math.min(width, this.dockAppItemSizeVp())) : width)
    .height(this.desktopLayoutMode === SmartDockLayoutMode.Tablet ? this.dockAppItemHeightVp() : height)
    .borderRadius(18)
    .backgroundColor('#202631')
    .onClick(action)
  }

  @Builder
  private DockChip(label: string) {
    Stack() {
      Text(label)
        .fontSize(10)
        .fontColor('#F7F7F8')
        .maxLines(1)
        .textAlign(TextAlign.Center)
    }
      .width(this.desktopLayoutMode === SmartDockLayoutMode.Tablet ? (label.length > 4 ? 52 : 44) : (label.length > 4 ? 58 : 48))
      .height(this.desktopLayoutMode === SmartDockLayoutMode.Tablet ? Math.max(34, this.dockAppItemHeightVp() - 10) : 40)
      .borderRadius(16)
      .backgroundColor('#202631')
      .onClick(() => {
      })
  }

  @Builder
  private DockChipAction(label: string, action: () => void, active: boolean = false) {
    Stack() {
      Text(label)
        .fontSize(10)
        .fontColor('#F7F7F8')
        .maxLines(1)
        .textAlign(TextAlign.Center)
    }
      .width(this.desktopLayoutMode === SmartDockLayoutMode.Tablet ? (label.length > 4 ? 52 : 44) : (label.length > 4 ? 58 : 48))
      .height(this.desktopLayoutMode === SmartDockLayoutMode.Tablet ? Math.max(34, this.dockAppItemHeightVp() - 10) : 40)
      .borderRadius(16)
      .backgroundColor(active ? this.displayAccentColor : '#202631')
      .onClick(action)
  }

  @Builder
  private RecentTaskPanel() {
    Column() {
      Row() {
        Column() {
          Text('Recent tasks')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#F7F7F8')
          Text('task_list.xml')
            .fontSize(11)
            .fontColor('#7D8795')
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Button('关闭')
          .height(32)
          .fontSize(11)
          .backgroundColor('#252B35')
          .fontColor('#F7F7F8')
          .onClick(() => {
            this.recentTasksVisible = false;
          })
      }
      .width('100%')

      if (this.recentTaskApps().length === 0) {
        Text('No recent tasks')
          .fontSize(13)
          .fontColor('#737B88')
          .margin({ top: 16, bottom: 4 })
      } else {
        ForEach(this.recentTaskApps(), (app: DockAppModel) => {
          this.RecentTaskRow(app)
        }, (app: DockAppModel) => app.id)
      }
    }
    .alignItems(HorizontalAlign.Start)
    .width(242)
    .padding(12)
    .margin({ bottom: Math.max(86, Math.round(this.dockHeightVp) + 34) })
    .borderRadius(18)
    .backgroundColor('#171C24')
    .border({ width: 1, color: '#303847' })
    .shadow({ radius: 18, color: '#66000000', offsetX: 0, offsetY: 8 })
  }

  @Builder
  private RecentTaskRow(app: DockAppModel) {
    Row({ space: 10 }) {
      Stack() {
        Text(this.initials(app.name))
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')

        if (app.running) {
          Blank()
            .width(20)
            .height(3)
            .borderRadius(2)
            .backgroundColor(this.displayAccentColor)
            .align(Alignment.Bottom)
        }
      }
      .width(42)
      .height(42)
      .borderRadius(12)
      .backgroundColor(app.accent)

      Column() {
        Text(app.name)
          .fontSize(14)
          .fontColor('#F7F7F8')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(app.running ? 'Running task' : 'Pinned app')
          .fontSize(11)
          .fontColor('#7D8795')
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .height(58)
    .padding({ left: 8, right: 8 })
    .margin({ top: 8 })
    .borderRadius(14)
    .backgroundColor('#202631')
    .onClick(() => {
      this.recentTasksVisible = false;
      this.launchApp(app);
    })
  }

  @Builder
  private NotificationPanel() {
    Column() {
      Row({ space: 8 }) {
        Column() {
          Text('Notifications')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#F7F7F8')
          Text('notification_panel.xml')
            .fontSize(11)
            .fontColor('#7D8795')
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Button('Clear')
          .height(32)
          .fontSize(11)
          .backgroundColor('#252B35')
          .fontColor('#F7F7F8')
          .onClick(() => {
            this.notificationPreviews =
              this.notificationPreviews.filter((notification: NotificationPreviewModel) => !notification.clearable);
          })

        Button('关闭')
          .height(32)
          .fontSize(11)
          .backgroundColor('#252B35')
          .fontColor('#F7F7F8')
          .onClick(() => {
            this.notificationPanelVisible = false;
          })
      }
      .width('100%')

      if (this.notificationPreviews.length === 0) {
        Text('No notifications')
          .fontSize(13)
          .fontColor('#737B88')
          .margin({ top: 16, bottom: 10 })
      } else {
        ForEach(this.notificationPreviews, (notification: NotificationPreviewModel) => {
          this.NotificationEntry(notification)
        }, (notification: NotificationPreviewModel) => notification.id)
      }

      Row({ space: 8 }) {
        this.NotificationQuickButton('N', this.showNotifications, () => {
          this.showNotifications = !this.showNotifications;
          this.persistNotificationSwitch();
        })
        this.NotificationQuickButton('Rot', false, () => {
        })
        this.NotificationQuickButton('Tap', false, () => {
        })
        this.NotificationQuickButton('Shot', false, () => {
          this.notificationPanelVisible = false;
        })
        this.NotificationQuickButton('Cast', false, () => {
          this.notificationPanelVisible = false;
        })
        this.NotificationQuickButton('Set', false, () => {
          this.notificationPanelVisible = false;
          this.getUIContext().getRouter().pushUrl({ url: 'pages/Settings' });
        })
      }
      .width('100%')
      .margin({ top: 10 })
    }
    .alignItems(HorizontalAlign.Start)
    .width(330)
    .padding(12)
    .margin({ right: 18, bottom: Math.max(86, Math.round(this.dockHeightVp) + 34) })
    .align(Alignment.BottomEnd)
    .borderRadius(18)
    .backgroundColor('#171C24')
    .border({ width: 1, color: '#303847' })
    .shadow({ radius: 18, color: '#66000000', offsetX: 0, offsetY: 8 })
  }

  @Builder
  private NotificationEntry(notification: NotificationPreviewModel) {
    Row({ space: 10 }) {
      Stack() {
        Text(this.initials(notification.appName))
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
      }
      .width(46)
      .height(46)
      .borderRadius(23)
      .backgroundColor(notification.accent)

      Column() {
        Row({ space: 6 }) {
          Text(notification.title)
            .fontSize(14)
            .fontColor('#F7F7F8')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)

          if (notification.clearable) {
            Button('X')
              .width(26)
              .height(24)
              .fontSize(10)
              .backgroundColor('#252B35')
              .fontColor('#AAB2C0')
              .onClick(() => {
                this.notificationPreviews =
                  this.notificationPreviews.filter((item: NotificationPreviewModel) => item.id !== notification.id);
              })
          }
        }
        .width('100%')

        Text(notification.text)
          .fontSize(12)
          .fontColor('#AAB2C0')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ top: 2 })

        if (notification.actions.length > 0) {
          Row({ space: 8 }) {
            ForEach(notification.actions, (action: string) => {
              Text(action)
                .fontSize(11)
                .fontColor(this.displayAccentColor)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }, (action: string) => `${notification.id}-${action}`)
          }
          .width('100%')
          .margin({ top: 4 })
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding({ left: 6, right: 6, top: 6, bottom: 6 })
    .margin({ top: 8 })
    .borderRadius(14)
    .backgroundColor('#202631')
  }

  @Builder
  private NotificationQuickButton(label: string, active: boolean, action: () => void) {
    Stack() {
      Text(label)
        .fontSize(label.length > 1 ? 9 : 12)
        .fontWeight(FontWeight.Medium)
        .fontColor('#F7F7F8')
        .maxLines(1)
        .textAlign(TextAlign.Center)
    }
    .width(40)
    .height(40)
    .borderRadius(20)
    .backgroundColor(active ? this.displayAccentColor : '#252B35')
    .onClick(action)
  }

  @Builder
  private AppDrawer() {
    Column() {
      Row({ space: 10 }) {
        Stack() {
          Text(this.drawerUserInitial())
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
        }
        .width(40)
        .height(40)
        .borderRadius(14)
        .backgroundColor(this.displayAccentColor)

        Text(this.drawerUserName())
          .fontSize(17)
          .fontWeight(FontWeight.Medium)
          .fontColor('#F7F7F8')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)

        this.DrawerIconButton('Power', () => {
          this.closeAppDrawer();
          this.dockVisible = false;
        })

        Button('关闭')
          .height(40)
          .fontSize(13)
          .backgroundColor('#2B3038')
          .fontColor('#F7F7F8')
          .onClick(() => {
            this.closeAppDrawer();
          })
      }
      .width('100%')

      TextInput({ placeholder: 'Search', text: this.appDrawerQuery })
        .height(42)
        .width('100%')
        .fontSize(15)
        .fontColor('#F7F7F8')
        .placeholderColor('#7D8795')
        .backgroundColor('#202631')
        .borderRadius(14)
        .padding({ left: 12, right: 12 })
        .margin({ top: 12 })
        .onChange((value: string) => {
          this.appDrawerQuery = value;
          this.appDrawerSection = '';
        })

      if (this.favoriteDrawerApps().length > 0 && this.appDrawerQuery.trim().length === 0 && this.appDrawerSection.length === 0) {
        Scroll() {
          Row({ space: 12 }) {
            ForEach(this.favoriteDrawerApps(), (app: DockAppModel) => {
              this.FavoriteDrawerTile(app)
            }, (app: DockAppModel) => app.id)
          }
          .padding({ left: 2, right: 2 })
        }
        .height(88)
        .margin({ top: 12 })
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
      }

      Blank()
        .height(1)
        .width('100%')
        .backgroundColor('#303847')
        .margin({ top: 12, bottom: 10 })

      Stack({ alignContent: Alignment.End }) {
        Grid() {
          ForEach(this.filteredDrawerApps(), (app: DockAppModel) => {
            GridItem() {
              this.DrawerAppTile(app)
            }
          }, (app: DockAppModel) => app.id)
        }
        .columnsTemplate(this.drawerColumnsTemplate())
        .columnsGap(12)
        .rowsGap(12)
        .padding({ top: 6, right: 34, bottom: 8 })
        .width('100%')
        .height('100%')

        if (this.filteredDrawerApps().length === 0) {
          Column() {
            Text('No apps')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#F7F7F8')
            Text(this.appDrawerQuery.trim().length > 0 ? this.appDrawerQuery.trim() : this.appDrawerSection)
              .fontSize(13)
              .fontColor('#7D8795')
              .margin({ top: 6 })
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
        }

        if (this.appDrawerQuery.trim().length === 0) {
          this.DrawerLetterSidebar()
        }
      }
      .width('100%')
      .layoutWeight(1)
    }
    .width(this.appDrawerWidth())
    .height(this.appDrawerHeight())
    .padding(18)
    .margin({ bottom: this.desktopDockEnabled && this.dockVisible ? 112 : 24 })
    .borderRadius(24)
    .backgroundColor('#171C24')
    .border({ width: 1, color: '#303847' })
  }

  @Builder
  private DrawerIconButton(label: string, action: () => void) {
    Stack() {
      Text(label.substring(0, 1))
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor('#F7F7F8')
    }
    .width(40)
    .height(40)
    .borderRadius(14)
    .backgroundColor('#202631')
    .onClick(action)
  }

  @Builder
  private FavoriteDrawerTile(app: DockAppModel) {
    Column() {
      Stack() {
        Text(this.initials(app.name))
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
      }
      .width(42)
      .height(42)
      .borderRadius(13)
      .backgroundColor(app.accent)

      Text(app.name)
        .fontSize(11)
        .fontColor('#C9D1DA')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .margin({ top: 5 })
    }
    .width(72)
    .height(82)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.closeAppDrawer();
      this.launchApp(app);
    })
  }

  @Builder
  private DrawerLetterSidebar() {
    Column() {
      ForEach(this.drawerSidebarLetters(), (letter: string) => {
        this.DrawerLetter(letter)
      }, (letter: string) => letter)
    }
    .width(34)
    .height('100%')
    .padding({ top: 4, bottom: 4 })
    .borderRadius(14)
    .backgroundColor('#202631')
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  private DrawerLetter(letter: string) {
    Stack() {
      Text(letter)
        .fontSize(this.appDrawerSection === letter ? 10 : 9)
        .fontWeight(this.appDrawerSection === letter ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.drawerLetterColor(letter))
        .textAlign(TextAlign.Center)
    }
    .width(28)
    .height(this.drawerSidebarLetters().length > 10 ? 16 : 30)
    .borderRadius(8)
    .backgroundColor(this.appDrawerSection === letter ? this.displayAccentColor : '#00000000')
    .margin({ top: this.drawerSidebarLetters().length > 10 ? 0 : 4, bottom: this.drawerSidebarLetters().length > 10 ? 0 : 4 })
    .onClick(() => {
      if (!this.drawerLetterEnabled(letter)) {
        return;
      }
      this.appDrawerSection = this.appDrawerSection === letter ? '' : letter;
    })
  }

  @Builder
  private DrawerAppTile(app: DockAppModel) {
    Column() {
      Stack() {
        Text(this.initials(app.name))
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
      }
      .width(52)
      .height(52)
      .borderRadius(14)
      .backgroundColor(app.accent)

      Text(app.name)
        .fontSize(12)
        .fontColor('#F7F7F8')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .margin({ top: 8 })
    }
    .width('100%')
    .height(92)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.closeAppDrawer();
      this.launchApp(app);
    })
  }

  private filteredDrawerApps(): DockAppModel[] {
    const visibleApps = this.visibleDrawerCatalogApps();
    const query = this.appDrawerQuery.trim();
    if (query.length > 0) {
      return AppDrawerSearchUtils.search(visibleApps, query).map((result): DockAppModel => result.app);
    }

    const sortedApps = AppDrawerSearchUtils.sortApps(visibleApps);
    if (this.appDrawerSection.length === 0) {
      return sortedApps;
    }
    return sortedApps.filter((app: DockAppModel) => AppDrawerSearchUtils.matchesSection(app, this.appDrawerSection));
  }

  private visibleDrawerCatalogApps(): DockAppModel[] {
    const hiddenKeys = this.hiddenDrawerAppKeys();
    if (hiddenKeys.length === 0) {
      return this.catalogApps;
    }
    return this.catalogApps.filter((app: DockAppModel) => !this.isDrawerAppHidden(app, hiddenKeys));
  }

  private favoriteDrawerApps(): DockAppModel[] {
    const visibleApps = this.visibleDrawerCatalogApps();
    const hiddenKeys = this.hiddenDrawerAppKeys();
    const favorites: DockAppModel[] = [];
    this.dockApps.forEach((dockApp: DockAppModel) => {
      if (!dockApp.pinned) {
        return;
      }
      if (hiddenKeys.length > 0 && this.isDrawerAppHidden(dockApp, hiddenKeys)) {
        return;
      }
      const catalogApp = visibleApps.find((app: DockAppModel) => app.id === dockApp.id || app.bundleName === dockApp.bundleName);
      const favorite = catalogApp !== undefined ? catalogApp : dockApp;
      if (favorites.find((item: DockAppModel) => item.id === favorite.id) === undefined) {
        favorites.push(favorite);
      }
    });
    return favorites;
  }

  private drawerAvailableSections(): string[] {
    return AppDrawerSearchUtils.availableSections(this.visibleDrawerCatalogApps());
  }

  private drawerSidebarLetters(): string[] {
    const available = this.drawerAvailableSections();
    if (available.length > 0 && available.length <= 8) {
      return available;
    }
    return AppDrawerSearchUtils.SECTION_LETTERS;
  }

  private drawerLetterEnabled(letter: string): boolean {
    return this.drawerAvailableSections().indexOf(letter) >= 0;
  }

  private drawerLetterColor(letter: string): string {
    if (this.appDrawerSection === letter) {
      return '#FFFFFF';
    }
    return this.drawerLetterEnabled(letter) ? '#C9D1DA' : '#4B5563';
  }

  private hiddenDrawerAppKeys(): string[] {
    if (!this.enableAppHidingGrid || this.hiddenAppsGrid.trim().length === 0) {
      return [];
    }

    return this.hiddenAppsGrid.split(',').map((item: string) => item.trim()).filter((item: string) => item.length > 0);
  }

  private isDrawerAppHidden(app: DockAppModel, hiddenKeys: string[]): boolean {
    return hiddenKeys.some((hidden: string): boolean => {
      return this.hiddenKeyMatchesDrawerApp(hidden, app);
    });
  }

  private hiddenKeyMatchesDrawerApp(hidden: string, app: DockAppModel): boolean {
    if (hidden === app.bundleName || hidden === app.id || hidden.startsWith(`${app.bundleName}#`)) {
      return true;
    }

    const normalizedHidden = hidden.toLowerCase();
    const normalizedName = app.name.toLowerCase();
    const normalizedId = app.id.toLowerCase();
    const normalizedBundle = app.bundleName.toLowerCase();
    if (normalizedHidden === normalizedName || normalizedHidden === normalizedId || normalizedHidden === normalizedBundle) {
      return true;
    }

    const tail = this.hiddenKeyTail(normalizedHidden);
    return tail.length > 0 && (tail === normalizedName || tail === normalizedId);
  }

  private hiddenKeyTail(value: string): string {
    const separators = ['#', '/', '.'];
    let tail = value;
    separators.forEach((separator: string) => {
      const index = tail.lastIndexOf(separator);
      if (index >= 0 && index < tail.length - 1) {
        tail = tail.substring(index + 1);
      }
    });
    return tail;
  }

  private drawerUserName(): string {
    const trimmed = this.userName.trim();
    return trimmed.length > 0 ? trimmed : 'User';
  }

  private drawerUserInitial(): string {
    return this.initials(this.drawerUserName());
  }

  private initials(value: string): string {
    return value.substring(0, 1).toUpperCase();
  }

  private widgetAccent(item: DesktopWidgetModel): string {
    return item.accent ?? RIGHT_WIDGET_PROVIDER_MODELS.find((provider: RightWidgetProviderModel) => provider.id === item.provider)?.accent ?? this.displayAccentColor;
  }

  private widgetGlyph(item: DesktopWidgetModel): string {
    return item.title.length > 0 ? item.title.substring(0, 1).toUpperCase() : 'W';
  }

  private widgetBodyText(item: DesktopWidgetModel): string {
    const provider = item.provider ?? 'smartdock.native';
    if (provider.indexOf('weather') >= 0) {
      return '24°C  晴朗  微风';
    }
    if (provider.indexOf('today') >= 0) {
      return '今天 2 个日程，1 个提醒';
    }
    if (provider.indexOf('notes') >= 0) {
      return '快速记录想法和待办事项';
    }
    if (provider.indexOf('system') >= 0) {
      return 'Wi-Fi 在线  电量 100%';
    }
    return item.subtitle;
  }

  private widgetOpacity(item: DesktopWidgetModel): number {
    return Math.max(0.2, Math.min(1, item.opacity ?? 0.9));
  }

  private widgetCornerRadius(item: DesktopWidgetModel): number {
    return Math.max(0, Math.min(36, Math.round(item.cornerRadiusVp ?? 20)));
  }

  private isRightWidgetLocked(item: DesktopWidgetModel): boolean {
    return item.locked ?? false;
  }

  private copyRightWidget(item: DesktopWidgetModel, page: number, cellX: number, cellY: number, spanX: number,
    spanY: number, opacity: number, cornerRadiusVp: number, locked: boolean): DesktopWidgetModel {
    return {
      id: item.id,
      provider: item.provider,
      title: item.title,
      subtitle: item.subtitle,
      page,
      cellX,
      cellY,
      spanX,
      spanY,
      defaultSpanX: item.defaultSpanX,
      defaultSpanY: item.defaultSpanY,
      opacity,
      cornerRadiusVp,
      locked,
      accent: item.accent
    };
  }

  private isTabletLandscape(): boolean {
    if (this.viewportWidthVp <= 0 || this.viewportHeightVp <= 0) {
      return false;
    }
    return this.viewportWidthVp >= this.viewportHeightVp;
  }

  private viewportShortSideVp(): number {
    if (this.viewportWidthVp <= 0 || this.viewportHeightVp <= 0) {
      return 0;
    }
    return Math.min(this.viewportWidthVp, this.viewportHeightVp);
  }

  private viewportWidthOrFallbackVp(): number {
    return this.viewportWidthVp > 0 ? this.viewportWidthVp : 480;
  }

  private isCompactTabletWorkspace(): boolean {
    const shortSide = this.viewportShortSideVp();
    if (shortSide <= 0) {
      return false;
    }
    return shortSide < TABLET_COMPACT_SMALLEST_WIDTH_VP || shortSide < TABLET_COMPACT_SHORT_SIDE_VP;
  }

  private isCompactLandscapeTabletWorkspace(): boolean {
    return this.isCompactTabletWorkspace() && this.isTabletLandscape();
  }

  private tabletGridBounds(): DesktopGridBounds {
    if (this.isCompactLandscapeTabletWorkspace()) {
      return {
        minColumns: 4,
        maxColumns: 6,
        defaultColumns: 6,
        minRows: 3,
        maxRows: 4,
        defaultRows: 4
      };
    }
    if (this.isCompactTabletWorkspace()) {
      return {
        minColumns: 3,
        maxColumns: 4,
        defaultColumns: 4,
        minRows: 4,
        maxRows: 6,
        defaultRows: 5
      };
    }
    return {
      minColumns: 6,
      maxColumns: 8,
      defaultColumns: 8,
      minRows: 5,
      maxRows: 7,
      defaultRows: 6
    };
  }

  private boundedTabletColumns(): number {
    const bounds = this.tabletGridBounds();
    const configured = Math.round(this.tabletDesktopColumns);
    if (!Number.isFinite(configured)) {
      return bounds.defaultColumns;
    }
    return Math.max(bounds.minColumns, Math.min(bounds.maxColumns, configured));
  }

  private boundedTabletRows(): number {
    const bounds = this.tabletGridBounds();
    const configured = Math.round(this.tabletDesktopRows);
    if (!Number.isFinite(configured)) {
      return bounds.defaultRows;
    }
    return Math.max(bounds.minRows, Math.min(bounds.maxRows, configured));
  }

  private desktopColumnsTemplate(): string {
    const columns = this.effectiveDesktopColumns();
    if (columns === 3) {
      return '1fr 1fr 1fr';
    }
    if (columns === 4) {
      return '1fr 1fr 1fr 1fr';
    }
    if (columns === 5) {
      return '1fr 1fr 1fr 1fr 1fr';
    }
    if (columns === 6) {
      return '1fr 1fr 1fr 1fr 1fr 1fr';
    }
    if (columns === 7) {
      return '1fr 1fr 1fr 1fr 1fr 1fr 1fr';
    }
    return '1fr 1fr 1fr 1fr 1fr 1fr 1fr 1fr';
  }

  private desktopRowsTemplate(): string {
    const rows = this.effectiveDesktopRows();
    if (rows === 3) {
      return '1fr 1fr 1fr';
    }
    if (rows === 4) {
      return '1fr 1fr 1fr 1fr';
    }
    if (rows === 5) {
      return '1fr 1fr 1fr 1fr 1fr';
    }
    if (rows === 6) {
      return '1fr 1fr 1fr 1fr 1fr 1fr';
    }
    return '1fr 1fr 1fr 1fr 1fr 1fr 1fr';
  }

  private effectiveDesktopColumns(): number {
    if (this.desktopLayoutMode === SmartDockLayoutMode.Tablet) {
      return this.boundedTabletColumns();
    }
    const configured = Math.max(3, Math.min(8, Math.round(this.desktopColumns)));
    return Math.max(3, Math.min(5, configured));
  }

  private effectiveDesktopRows(): number {
    if (this.desktopLayoutMode === SmartDockLayoutMode.Tablet) {
      return this.boundedTabletRows();
    }
    return Math.max(3, Math.min(7, Math.round(this.desktopRows)));
  }

  private tabletDockMetrics(): DesktopDockMetrics {
    if (this.isCompactLandscapeTabletWorkspace()) {
      return {
        heightVp: 52,
        bottomMarginVp: 4,
        horizontalPaddingVp: 8,
        verticalPaddingVp: 5,
        minWidthVp: 104,
        maxWidthRatio: 0.92,
        itemSizeVp: 48,
        minItemSizeVp: 40,
        iconSizeVp: 36,
        minIconSizeVp: 28
      };
    }
    if (this.isCompactTabletWorkspace()) {
      return {
        heightVp: 58,
        bottomMarginVp: 6,
        horizontalPaddingVp: 10,
        verticalPaddingVp: 5,
        minWidthVp: 112,
        maxWidthRatio: 0.9,
        itemSizeVp: 52,
        minItemSizeVp: 44,
        iconSizeVp: 40,
        minIconSizeVp: 30
      };
    }
    return {
      heightVp: 72,
      bottomMarginVp: 8,
      horizontalPaddingVp: 12,
      verticalPaddingVp: 6,
      minWidthVp: 132,
      maxWidthRatio: 0.78,
      itemSizeVp: 60,
      minItemSizeVp: 48,
      iconSizeVp: 46,
      minIconSizeVp: 36
    };
  }

  private tabletGridTopClearanceVp(): number {
    if (this.isCompactLandscapeTabletWorkspace()) {
      return TABLET_COMPACT_LAND_GRID_TOP_CLEARANCE_VP;
    }
    if (this.isCompactTabletWorkspace()) {
      return TABLET_COMPACT_GRID_TOP_CLEARANCE_VP;
    }
    return TABLET_GRID_TOP_CLEARANCE_VP;
  }

  private tabletGridEdgeGestureClearanceVp(): number {
    return this.isCompactTabletWorkspace()
      ? TABLET_COMPACT_GRID_EDGE_GESTURE_CLEARANCE_VP
      : TABLET_GRID_EDGE_GESTURE_CLEARANCE_VP;
  }

  private tabletGridDockClearanceVp(): number {
    return this.isCompactTabletWorkspace()
      ? TABLET_COMPACT_GRID_DOCK_CLEARANCE_VP
      : TABLET_GRID_DOCK_CLEARANCE_VP;
  }

  private tabletGridBottomClearanceVp(): number {
    return this.isCompactTabletWorkspace()
      ? TABLET_COMPACT_GRID_BOTTOM_CLEARANCE_VP
      : TABLET_GRID_BOTTOM_CLEARANCE_VP;
  }

  private tabletWorkspaceHorizontalMarginRatio(): number {
    if (this.isCompactLandscapeTabletWorkspace()) {
      return TABLET_COMPACT_LAND_GRID_HORIZONTAL_MARGIN_RATIO;
    }
    if (this.isCompactTabletWorkspace()) {
      return TABLET_COMPACT_GRID_HORIZONTAL_MARGIN_RATIO;
    }
    return this.isTabletLandscape() ? TABLET_GRID_HORIZONTAL_MARGIN_RATIO : TABLET_GRID_HORIZONTAL_MARGIN_PORT_RATIO;
  }

  private tabletWorkspaceHorizontalMarginVp(): number {
    return Math.round(this.viewportWidthOrFallbackVp() * this.tabletWorkspaceHorizontalMarginRatio());
  }

  private tabletWorkspaceStartMarginVp(): number {
    return Math.max(this.tabletWorkspaceHorizontalMarginVp(), this.tabletGridEdgeGestureClearanceVp());
  }

  private tabletWorkspaceEndMarginVp(): number {
    return Math.max(this.tabletWorkspaceHorizontalMarginVp(), this.tabletGridEdgeGestureClearanceVp());
  }

  private tabletWorkspaceTopMarginVp(): number {
    return this.tabletGridTopClearanceVp();
  }

  private tabletWorkspaceBottomMarginVp(): number {
    if (this.tabletDockSpaceReserved()) {
      const dockMetrics = this.tabletDockMetrics();
      return Math.max(
        dockMetrics.heightVp + dockMetrics.bottomMarginVp + this.tabletGridDockClearanceVp(),
        this.tabletGridBottomClearanceVp()
      );
    }
    return this.tabletGridBottomClearanceVp();
  }

  private tabletPageIndicatorBottomMarginVp(): number {
    if (this.desktopEditMode) {
      return this.desktopEditPanelBottomMarginVp() + DESKTOP_LAYOUT_EDIT_PANEL_HEIGHT_VP + 12;
    }
    if (this.rightWidgetEditMode) {
      return this.rightWidgetPanelBottomMarginVp() + RIGHT_WIDGET_EDITOR_PANEL_HEIGHT_VP + 12;
    }
    if (!this.tabletDockSpaceReserved()) {
      return TABLET_PAGE_INDICATOR_DISABLED_BOTTOM_GAP_VP;
    }
    const dockMetrics = this.tabletDockMetrics();
    const dockTopDistance = dockMetrics.heightVp + dockMetrics.bottomMarginVp;
    const workspaceBottomDistance = Math.max(this.tabletWorkspaceBottomMarginVp(), dockTopDistance);
    return Math.max(
      dockTopDistance,
      Math.round((workspaceBottomDistance + dockTopDistance - TABLET_PAGE_INDICATOR_HEIGHT_VP) / 2)
    );
  }

  private tabletDockSpaceReserved(): boolean {
    return this.desktopDockEnabled && (this.dockVisible || (this.desktopEditMode && this.desktopDockVisibleBeforeEdit));
  }

  private dockHorizontalPaddingVp(): number {
    return this.desktopLayoutMode === SmartDockLayoutMode.Tablet ? this.tabletDockMetrics().horizontalPaddingVp : 12;
  }

  private dockSurfaceHeightVp(): number {
    return this.desktopLayoutMode === SmartDockLayoutMode.Tablet
      ? this.tabletDockMetrics().heightVp
      : Math.max(72, Math.round(this.dockHeightVp));
  }

  private dockSurfaceBottomMarginVp(): number {
    return this.desktopLayoutMode === SmartDockLayoutMode.Tablet ? this.tabletDockMetrics().bottomMarginVp : 18;
  }

  private dockAppIconSizeVp(): number {
    return this.desktopLayoutMode === SmartDockLayoutMode.Tablet ? this.tabletDockMetrics().iconSizeVp : 36;
  }

  private dockAppItemSizeVp(): number {
    return this.desktopLayoutMode === SmartDockLayoutMode.Tablet ? this.tabletDockMetrics().itemSizeVp : 40;
  }

  private dockAppItemHeightVp(): number {
    if (this.desktopLayoutMode !== SmartDockLayoutMode.Tablet) {
      return 60;
    }
    const metrics = this.tabletDockMetrics();
    return Math.min(metrics.itemSizeVp, Math.max(metrics.minItemSizeVp, metrics.heightVp - metrics.verticalPaddingVp * 2));
  }

  private dockEstimatedContentWidthVp(): number {
    const widths: number[] = [];
    const itemSize = this.dockAppItemSizeVp();
    if (this.enableNavApps) {
      widths.push(Math.max(46, Math.min(60, itemSize)));
    }
    if (this.enableNavBack) {
      widths.push(Math.max(46, Math.min(54, itemSize)));
    }
    this.visibleDockApps().forEach(() => {
      widths.push(itemSize);
    });
    if (this.enableQuickNotifications) {
      widths.push(52);
    }
    if (this.enableQuickWifi) {
      widths.push(44);
    }
    if (this.enableQuickBluetooth) {
      widths.push(44);
    }
    if (this.enableQuickVolume) {
      widths.push(44);
    }
    if (this.enableQuickBattery) {
      widths.push(this.showBatteryLevel ? 52 : 44);
    }
    if (this.enableQuickDate) {
      widths.push(52);
    }
    if (this.enableQuickPin) {
      widths.push(44);
    }
    if (this.enableNavRecents) {
      widths.push(52);
    }
    if (this.enableNavAssist) {
      widths.push(52);
    }
    if (this.enableNavHome) {
      widths.push(Math.max(46, Math.min(60, itemSize)));
    }
    const itemWidth = widths.reduce((total: number, width: number) => total + width, 0);
    return itemWidth + Math.max(0, widths.length - 1) * 8 + this.dockHorizontalPaddingVp() * 2;
  }

  private dockSurfaceWidth(): string | number {
    if (this.desktopLayoutMode !== SmartDockLayoutMode.Tablet) {
      return '94%';
    }
    const metrics = this.tabletDockMetrics();
    const maxWidth = this.viewportWidthOrFallbackVp() * metrics.maxWidthRatio;
    return Math.round(Math.min(maxWidth, Math.max(metrics.minWidthVp, this.dockEstimatedContentWidthVp())));
  }

  private drawerColumnsTemplate(): string {
    const columns = Math.max(3, Math.min(6, Math.round(this.appMenuColumns)));
    if (columns === 3) {
      return '1fr 1fr 1fr';
    }
    if (columns === 4) {
      return '1fr 1fr 1fr 1fr';
    }
    if (columns === 5) {
      return '1fr 1fr 1fr 1fr 1fr';
    }
    return '1fr 1fr 1fr 1fr 1fr 1fr';
  }

  private appDrawerWidth(): string | number {
    if (this.appMenuFullscreen) {
      return '100%';
    }
    return '94%';
  }

  private appDrawerHeight(): string | number {
    if (this.appMenuFullscreen) {
      return '74%';
    }
    return Math.max(320, Math.min(900, Math.round(this.appMenuHeightVp)));
  }

  @Builder
  private DockActivator() {
    if (this.dockActivationMethod === DockActivationMethod.Handle) {
      Row() {
        Button('')
          .width(98)
          .height(20)
          .borderRadius(10)
          .backgroundColor('#F7F7F8')
          .opacity(this.handleOpacity)
          .onClick(() => {
            this.dockVisible = true;
          })
      }
      .width('92%')
      .height(64)
      .padding({ left: 18, right: 18 })
      .margin({ bottom: 24 })
      .justifyContent(this.handlePosition === 'end' ? FlexAlign.End : FlexAlign.Start)
    } else {
      Row() {
        Button('')
          .width('92%')
          .height(Math.max(42, Math.round(this.dockActivationAreaVp) + 24))
          .borderRadius(8)
          .backgroundColor(this.displayAccentColor)
          .opacity(0.2)
          .onClick(() => {
            this.dockVisible = true;
          })
      }
      .width('100%')
      .height(Math.max(62, Math.round(this.dockActivationAreaVp) + 36))
      .margin({ bottom: 24 })
      .justifyContent(FlexAlign.Center)
    }
  }

  private pageApps(page: number): DesktopAppGridItem[] {
    return this.desktopApps
      .filter((item: DesktopAppGridItem) => item.page === page)
      .map((item: DesktopAppGridItem): DesktopAppGridItem => this.normalizeDesktopItem(item))
      .sort((a: DesktopAppGridItem, b: DesktopAppGridItem) => {
        const rowDelta = a.cellY - b.cellY;
        return rowDelta !== 0 ? rowDelta : a.cellX - b.cellX;
      });
  }

  private currentPageApps(): DesktopAppGridItem[] {
    return this.pageApps(this.currentPage);
  }

  private pageWidgets(page: number): DesktopWidgetModel[] {
    return this.widgets
      .filter((item: DesktopWidgetModel) => item.page === page)
      .map((item: DesktopWidgetModel): DesktopWidgetModel => this.normalizeWidget(item))
      .sort((a: DesktopWidgetModel, b: DesktopWidgetModel) => {
        const rowDelta = a.cellY - b.cellY;
        return rowDelta !== 0 ? rowDelta : a.cellX - b.cellX;
      });
  }

  private currentPageWidgets(): DesktopWidgetModel[] {
    return this.pageWidgets(this.currentPage);
  }

  private desktopPageCount(): number {
    const explicitCount = Math.max(1, Math.min(DESKTOP_MAX_PAGES, Math.round(this.desktopPageCountValue)));
    return Math.max(explicitCount, this.maxDesktopPage() + 1, this.maxReservedDesktopPage() + 1, this.desktopHomePage + 1);
  }

  private maxDesktopPage(): number {
    const appMax = this.desktopApps.reduce((maxPage: number, item: DesktopAppGridItem) => {
      return Math.max(maxPage, item.page);
    }, 0);
    const widgetMax = this.widgets.reduce((maxPage: number, item: DesktopWidgetModel) => {
      return Math.max(maxPage, item.page);
    }, 0);
    return Math.max(appMax, widgetMax, 0);
  }

  private maxReservedDesktopPage(): number {
    const reservedPages = this.reservedDesktopPageList();
    return reservedPages.reduce((maxPage: number, page: number) => {
      return Math.max(maxPage, page);
    }, 0);
  }

  private desktopPageIndexes(): number[] {
    const pages: number[] = [];
    const count = this.desktopPageCount();
    for (let page = 0; page < count; page += 1) {
      pages.push(page);
    }
    return pages;
  }

  private shouldShowDesktopPageIndicator(): boolean {
    return this.desktopPageCount() > 1 || this.desktopEditMode;
  }

  private goToDesktopPage(page: number): void {
    this.currentPage = Math.max(0, Math.min(page, this.desktopPageCount() - 1));
    this.selectedDesktopAppId = '';
  }

  private goToDesktopPageAndPersist(page: number): void {
    const previousPage = this.currentPage;
    const targetPage = Math.max(0, Math.min(page, this.desktopPageCount() - 1));
    if (targetPage !== previousPage) {
      this.startDesktopPageTransition(previousPage, targetPage);
      this.goToDesktopPage(targetPage);
      this.persistCurrentLayout();
    }
  }

  private desktopPageLabel(): string {
    const homeSuffix = this.currentPage === this.desktopHomePage ? ' Home' : '';
    return `Page ${this.currentPage + 1}/${this.desktopPageCount()}${homeSuffix}`;
  }

  private pageHasDesktopContent(page: number): boolean {
    return this.desktopApps.some((item: DesktopAppGridItem) => item.page === page) ||
      this.widgets.some((item: DesktopWidgetModel) => item.page === page);
  }

  private reservedDesktopPageList(): number[] {
    const pages: number[] = [];
    if (this.reservedEmptyDesktopPages.length === 0) {
      return pages;
    }
    this.reservedEmptyDesktopPages.split(',').forEach((part: string) => {
      const parsed = Number(part.trim());
      if (Number.isFinite(parsed)) {
        const page = Math.round(parsed);
        if (page >= 0 && page < DESKTOP_MAX_PAGES && pages.indexOf(page) < 0) {
          pages.push(page);
        }
      }
    });
    return pages.sort((a: number, b: number) => a - b);
  }

  private serializeReservedDesktopPages(pages: number[]): string {
    const uniquePages: number[] = [];
    pages.forEach((page: number) => {
      const safePage = Math.round(page);
      if (safePage >= 0 && safePage < DESKTOP_MAX_PAGES && uniquePages.indexOf(safePage) < 0) {
        uniquePages.push(safePage);
      }
    });
    return uniquePages.sort((a: number, b: number) => a - b).join(',');
  }

  private desktopPageTransitionDistanceVp(): number {
    const measuredWidth = this.desktopGridWidthVp > 0 ? this.desktopGridWidthVp : this.viewportWidthOrFallbackVp();
    return Math.max(240, measuredWidth * DESKTOP_PAGE_ENTER_DISTANCE_RATIO);
  }

  private desktopPageIncomingTranslationX(): number {
    if (!this.desktopPageTransitionActive) {
      return 0;
    }
    const progress = Math.max(0, Math.min(1, this.desktopPageTransitionProgress));
    return this.desktopPageTransitionDirection * this.desktopPageTransitionDistanceVp() * (1 - progress);
  }

  private desktopPageOutgoingTranslationX(): number {
    if (!this.desktopPageTransitionActive) {
      return 0;
    }
    const progress = Math.max(0, Math.min(1, this.desktopPageTransitionProgress));
    return -this.desktopPageTransitionDirection * this.desktopPageTransitionDistanceVp() * progress;
  }

  private desktopPageIncomingOpacity(): number {
    if (!this.desktopPageTransitionActive) {
      return 1;
    }
    return 0.96 + Math.max(0, Math.min(1, this.desktopPageTransitionProgress)) * 0.04;
  }

  private desktopPageOutgoingOpacity(): number {
    if (!this.desktopPageTransitionActive) {
      return 1;
    }
    return 1 - Math.max(0, Math.min(1, this.desktopPageTransitionProgress)) * 0.1;
  }

  private startDesktopPageTransition(previousPage: number, targetPage: number): void {
    if (previousPage === targetPage || this.desktopGridWidthVp <= 0 || this.desktopGridHeightVp <= 0) {
      this.desktopPageTransitionActive = false;
      this.desktopPageTransitionOutgoingPage = -1;
      this.desktopPageTransitionDirection = 0;
      this.desktopPageTransitionProgress = 1;
      return;
    }
    if (this.desktopPageTransitionTimer >= 0) {
      clearTimeout(this.desktopPageTransitionTimer);
      this.desktopPageTransitionTimer = -1;
    }
    const generation = ++this.desktopPageTransitionGeneration;
    this.desktopPageTransitionOutgoingPage = previousPage;
    this.desktopPageTransitionDirection = targetPage > previousPage ? 1 : -1;
    this.desktopPageTransitionProgress = 0;
    this.desktopPageTransitionActive = true;
    setTimeout(() => {
      if (generation === this.desktopPageTransitionGeneration) {
        this.desktopPageTransitionProgress = 1;
      }
    }, 16);
    this.desktopPageTransitionTimer = setTimeout(() => {
      if (generation === this.desktopPageTransitionGeneration) {
        this.desktopPageTransitionActive = false;
        this.desktopPageTransitionOutgoingPage = -1;
        this.desktopPageTransitionDirection = 0;
        this.desktopPageTransitionProgress = 1;
        this.desktopPageTransitionTimer = -1;
      }
    }, DESKTOP_PAGE_ANIMATION_DURATION_MS + 80);
  }

  private syncDesktopPageState(): void {
    const count = this.desktopPageCount();
    this.desktopPageCountValue = count;
    this.currentPage = Math.max(0, Math.min(this.currentPage, count - 1));
    this.desktopHomePage = Math.max(0, Math.min(this.desktopHomePage, count - 1));
    const reservedPages = this.reservedDesktopPageList().filter((page: number) => {
      return page < count && !this.pageHasDesktopContent(page);
    });
    this.reservedEmptyDesktopPages = this.serializeReservedDesktopPages(reservedPages);
  }

  private canHandleDesktopPageSwipe(): boolean {
    return !this.desktopEditMode &&
      !this.rightWidgetEditMode &&
      this.draggingDesktopAppId.length === 0 &&
      this.desktopDragArmedAppId.length === 0 &&
      this.draggingRightWidgetId.length === 0 &&
      this.draggingDockAppId.length === 0 &&
      this.dockDragArmedAppId.length === 0 &&
      !this.desktopMenuVisible &&
      !this.desktopAppMenuVisible &&
      !this.dockAppMenuVisible &&
      !this.addDesktopAppPanelVisible &&
      !this.addRightWidgetPanelVisible &&
      !this.appDrawerVisible &&
      !this.recentTasksVisible &&
      !this.notificationPanelVisible;
  }

  private handleDesktopPageSwipe(event: GestureEvent): void {
    if (!this.canHandleDesktopPageSwipe()) {
      return;
    }
    const dx = event.offsetX;
    const dy = event.offsetY;
    const threshold = Math.max(DESKTOP_PAGE_SWIPE_THRESHOLD_VP, Math.min(160, this.viewportWidthVp * 0.06));
    if (Math.abs(dx) < threshold || Math.abs(dx) <= Math.abs(dy) * 1.25) {
      return;
    }
    this.requestDesktopPageSwipe(dx < 0 ? 1 : -1);
  }

  private requestDesktopPageSwipe(direction: number): boolean {
    if (direction === 0) {
      return false;
    }
    const targetPage = Math.max(0, Math.min(this.currentPage + direction, this.desktopPageCount() - 1));
    if (targetPage === this.currentPage) {
      return false;
    }
    this.goToDesktopPageAndPersist(targetPage);
    return true;
  }

  private appForKey(appKey: string): DockAppModel | undefined {
    const catalogApp = HOME_STATE.appForKey(appKey, this.catalogApps);
    if (catalogApp !== undefined) {
      return catalogApp;
    }
    return HOME_STATE.appForKey(appKey);
  }

  private selectedDesktopApp(): DesktopAppGridItem | undefined {
    if (this.selectedDesktopAppId.length === 0) {
      return undefined;
    }
    return this.desktopApps.find((item: DesktopAppGridItem) => item.id === this.selectedDesktopAppId);
  }

  private selectedDesktopAppName(): string {
    const selected = this.selectedDesktopApp();
    if (selected === undefined) {
      return 'Select an icon';
    }
    return this.appForKey(selected.appKey)?.name ?? selected.appKey;
  }

  private selectedRightWidget(): DesktopWidgetModel | undefined {
    if (this.selectedRightWidgetId.length === 0) {
      return undefined;
    }
    const widget = this.widgets.find((item: DesktopWidgetModel) => item.id === this.selectedRightWidgetId);
    return widget === undefined ? undefined : this.normalizeWidget(widget);
  }

  private selectedRightWidgetSpanLabel(): string {
    const selected = this.selectedRightWidget();
    if (selected === undefined) {
      return '小组件';
    }
    return `${selected.spanX} x ${selected.spanY} 小组件`;
  }

  private selectedRightWidgetHint(): string {
    const selected = this.selectedRightWidget();
    if (selected === undefined) {
      return '点击卡片可选中。';
    }
    return this.isRightWidgetLocked(selected) ? '先解锁这个小组件，才能移动或调整尺寸。' : '可拖动、调整尺寸、透明度和圆角。';
  }

  private desktopAppMenuItem(): DesktopAppGridItem | undefined {
    if (this.desktopAppMenuItemId.length === 0) {
      return undefined;
    }
    return this.desktopApps.find((item: DesktopAppGridItem) => item.id === this.desktopAppMenuItemId);
  }

  private desktopAppMenuTitle(): string {
    const item = this.desktopAppMenuItem();
    if (item === undefined) {
      return 'Desktop app';
    }
    return this.appForKey(item.appKey)?.name ?? item.appKey;
  }

  private dockAppMenuItem(): DockAppModel | undefined {
    if (this.dockAppMenuAppId.length === 0) {
      return undefined;
    }
    return this.dockApps.find((app: DockAppModel) => app.id === this.dockAppMenuAppId);
  }

  private dockAppMenuTitle(): string {
    const app = this.dockAppMenuItem();
    return app?.name ?? 'Dock app';
  }

  private actionMenuWidth(): number {
    return 190;
  }

  private actionMenuHeight(optionCount: number): number {
    return 10 + optionCount * 42;
  }

  private desktopContextMenuOptionCount(): number {
    return 17;
  }

  private desktopContextMenuWidth(): number {
    return this.desktopMenuPane === 'settings' ? 430 : this.actionMenuWidth();
  }

  private desktopContextMenuHeight(): number {
    const viewportHeight = this.viewportHeightVp > 0 ? this.viewportHeightVp : 800;
    const dockTop = this.desktopDockEnabled && this.dockVisible
      ? viewportHeight - this.dockSurfaceBottomMarginVp() - this.dockSurfaceHeightVp()
      : viewportHeight;
    const bottomLimit = Math.min(viewportHeight, dockTop) - DESKTOP_FLOATING_MENU_SIDE_GAP_VP;
    if (this.desktopMenuPane === 'settings') {
      return Math.min(560, Math.max(360, bottomLimit - DESKTOP_FLOATING_MENU_SIDE_GAP_VP));
    }
    return Math.min(
      this.actionMenuHeight(this.desktopContextMenuOptionCount()),
      Math.max(220, bottomLimit - DESKTOP_FLOATING_MENU_SIDE_GAP_VP)
    );
  }

  private desktopAppMenuOptionCount(): number {
    return this.desktopAppMenuPane === 'open_as' ? 5 : 5;
  }

  private dockAppMenuOptionCount(): number {
    return this.dockAppMenuPane === 'open_as' ? 5 : 4;
  }

  private floatingMenuX(anchorX: number, width: number = this.actionMenuWidth()): number {
    const viewportWidth = this.viewportWidthOrFallbackVp();
    const safeAnchorX = anchorX > 0 ? anchorX : DESKTOP_FLOATING_MENU_SIDE_GAP_VP + width / 2;
    return Math.max(
      DESKTOP_FLOATING_MENU_SIDE_GAP_VP,
      Math.min(safeAnchorX - width / 2, viewportWidth - width - DESKTOP_FLOATING_MENU_SIDE_GAP_VP)
    );
  }

  private floatingMenuY(anchorY: number, optionCount: number, preferAbove: boolean): number {
    const viewportHeight = this.viewportHeightVp > 0 ? this.viewportHeightVp : 800;
    const dockTop = this.desktopDockEnabled && this.dockVisible
      ? viewportHeight - this.dockSurfaceBottomMarginVp() - this.dockSurfaceHeightVp()
      : viewportHeight;
    const bottomLimit = Math.min(viewportHeight, dockTop) - DESKTOP_FLOATING_MENU_SIDE_GAP_VP;
    const height = Math.min(
      this.actionMenuHeight(optionCount),
      Math.max(120, bottomLimit - DESKTOP_FLOATING_MENU_SIDE_GAP_VP)
    );
    const safeAnchorY = anchorY > 0 ? anchorY : 96;
    const belowY = safeAnchorY + 8;
    const aboveY = safeAnchorY - height - 8;
    const candidate = preferAbove || belowY + height > bottomLimit ? aboveY : belowY;
    return Math.max(DESKTOP_FLOATING_MENU_SIDE_GAP_VP, Math.min(candidate, bottomLimit - height));
  }

  private floatingMenuYByHeight(anchorY: number, height: number, preferAbove: boolean): number {
    const viewportHeight = this.viewportHeightVp > 0 ? this.viewportHeightVp : 800;
    const dockTop = this.desktopDockEnabled && this.dockVisible
      ? viewportHeight - this.dockSurfaceBottomMarginVp() - this.dockSurfaceHeightVp()
      : viewportHeight;
    const bottomLimit = Math.min(viewportHeight, dockTop) - DESKTOP_FLOATING_MENU_SIDE_GAP_VP;
    const safeAnchorY = anchorY > 0 ? anchorY : 96;
    const belowY = safeAnchorY + 8;
    const aboveY = safeAnchorY - height - 8;
    const candidate = preferAbove || belowY + height > bottomLimit ? aboveY : belowY;
    return Math.max(DESKTOP_FLOATING_MENU_SIDE_GAP_VP, Math.min(candidate, bottomLimit - height));
  }

  private desktopMenuX(): number {
    return this.floatingMenuX(this.desktopMenuAnchorX, this.desktopContextMenuWidth());
  }

  private desktopMenuY(): number {
    return this.floatingMenuYByHeight(this.desktopMenuAnchorY, this.desktopContextMenuHeight(), false);
  }

  private desktopAppMenuX(): number {
    return this.floatingMenuX(this.desktopAppMenuAnchorX);
  }

  private desktopAppMenuY(): number {
    return this.floatingMenuY(this.desktopAppMenuAnchorY, this.desktopAppMenuOptionCount(), false);
  }

  private dockAppMenuX(): number {
    return this.floatingMenuX(this.dockAppMenuAnchorX);
  }

  private dockAppMenuY(): number {
    return this.floatingMenuY(this.dockAppMenuAnchorY, this.dockAppMenuOptionCount(), true);
  }

  private desktopEditPanelWidth(): string | number {
    if (this.viewportWidthVp <= 0) {
      return '92%';
    }
    const available = Math.max(320, this.viewportWidthVp - 48);
    return Math.min(1180, available);
  }

  private rightWidgetEditorCollapsedWidth(): number {
    const panelWidth = this.desktopEditPanelWidth();
    if (typeof panelWidth === 'number') {
      return Math.min(360, panelWidth);
    }
    return 360;
  }

  private rightWidgetPanelWidth(): string | number {
    if (this.viewportWidthVp <= 0) {
      return '88%';
    }
    const available = Math.max(320, this.viewportWidthVp - 48);
    return Math.min(720, available);
  }

  private rightWidgetPickerColumnsTemplate(): string {
    return this.viewportWidthOrFallbackVp() >= 720 ? '1fr 1fr 1fr 1fr' : '1fr 1fr';
  }

  private desktopEditPanelBottomMarginVp(): number {
    if (this.desktopLayoutMode === SmartDockLayoutMode.Tablet && this.viewportHeightVp > 0) {
      const rootHeight = this.viewportHeightVp;
      const gridTop = this.tabletWorkspaceTopMarginVp();
      const gridBottom = this.tabletWorkspaceBottomMarginVp();
      const gridHeight = Math.max(1, rootHeight - gridTop - gridBottom);
      const pivotY = gridHeight / 2;
      const previewTop = gridTop + pivotY - (pivotY * DESKTOP_LAYOUT_EDIT_SCALE) + DESKTOP_LAYOUT_EDIT_TRANSLATION_Y_VP;
      const previewBottom = previewTop + (gridHeight * DESKTOP_LAYOUT_EDIT_SCALE);
      const desiredTop = previewBottom + DESKTOP_LAYOUT_EDIT_PANEL_PREVIEW_GAP_VP;
      const bottomMargin = rootHeight - desiredTop - DESKTOP_LAYOUT_EDIT_PANEL_HEIGHT_VP;
      return Math.max(8, Math.round(bottomMargin));
    }
    if (this.desktopDockEnabled && this.dockVisible) {
      return this.dockSurfaceHeightVp() + this.dockSurfaceBottomMarginVp() + 24;
    }
    return 18;
  }

  private rightWidgetPanelBottomMarginVp(): number {
    if (this.desktopDockEnabled && this.dockVisible) {
      return this.dockSurfaceHeightVp() + this.dockSurfaceBottomMarginVp() + 24;
    }
    return 18;
  }

  private desktopStatusBottomMarginVp(): number {
    if (this.desktopEditMode) {
      return this.desktopEditPanelBottomMarginVp() + DESKTOP_LAYOUT_EDIT_PANEL_HEIGHT_VP + 12;
    }
    if (this.rightWidgetEditMode) {
      return this.rightWidgetPanelBottomMarginVp() + RIGHT_WIDGET_EDITOR_PANEL_HEIGHT_VP + 12;
    }
    if (this.desktopDockEnabled && this.dockVisible) {
      return 120;
    }
    return 28;
  }

  private desktopEditCategoryTitle(): string {
    if (this.desktopEditCategory === 'icon_pack') {
      return '图标包';
    }
    if (this.desktopEditCategory === 'grid') {
      return '桌面网格';
    }
    if (this.desktopEditCategory === 'font_size') {
      return '字体大小';
    }
    if (this.desktopEditCategory === 'pages') {
      return '页面';
    }
    if (this.desktopEditCategory === 'layout') {
      return '布局';
    }
    return '图标大小';
  }

  private desktopColumnOptionValues(): number[] {
    if (this.desktopLayoutMode === SmartDockLayoutMode.Tablet) {
      const bounds = this.tabletGridBounds();
      const values: number[] = [];
      for (let value = bounds.minColumns; value <= bounds.maxColumns; value += 1) {
        values.push(value);
      }
      return values;
    }
    return [3, 4, 5];
  }

  private desktopRowOptionValues(): number[] {
    if (this.desktopLayoutMode === SmartDockLayoutMode.Tablet) {
      const bounds = this.tabletGridBounds();
      const values: number[] = [];
      for (let value = bounds.minRows; value <= bounds.maxRows; value += 1) {
        values.push(value);
      }
      return values;
    }
    return [3, 4, 5, 6, 7];
  }

  private availableDesktopApps(): DockAppModel[] {
    const pinnedKeys = new Set<string>();
    this.desktopApps.forEach((item: DesktopAppGridItem) => {
      pinnedKeys.add(item.appKey);
    });
    return this.catalogApps
      .filter((app: DockAppModel) => !pinnedKeys.has(app.id) && !pinnedKeys.has(app.bundleName))
      .sort((a: DockAppModel, b: DockAppModel) => a.name.localeCompare(b.name));
  }

  private desktopGridGap(): number {
    if (this.desktopLayoutMode === SmartDockLayoutMode.Tablet) {
      return this.isCompactTabletWorkspace() ? 6 : 8;
    }
    return 18;
  }

  private desktopGridPadding(): number {
    return this.desktopLayoutMode === SmartDockLayoutMode.Tablet ? 0 : 20;
  }

  private activeDesktopWallpaperUri(): string {
    if (this.desktopLayoutMode === SmartDockLayoutMode.Tablet && this.tabletDesktopWallpaperUri.length > 0) {
      return this.tabletDesktopWallpaperUri;
    }
    return this.desktopWallpaperUri;
  }

  private desktopDragTargetVisible(): boolean {
    return this.draggingDesktopAppId.length > 0 &&
      !this.desktopDragOverDock &&
      this.desktopDragTargetPage === this.currentPage &&
      this.desktopDragTargetCellX >= 0 &&
      this.desktopDragTargetCellY >= 0 &&
      this.desktopGridWidthVp > 0 &&
      this.desktopGridHeightVp > 0;
  }

  private desktopDragCrossPageVisible(): boolean {
    return this.draggingDesktopAppId.length > 0 &&
      !this.desktopDragOverDock &&
      this.desktopDragTargetPage !== this.currentPage &&
      this.desktopGridWidthVp > 0 &&
      this.desktopGridHeightVp > 0;
  }

  private desktopDragEdgeDirection(): number {
    if (this.desktopDragTargetPage < this.currentPage) {
      return -1;
    }
    if (this.desktopDragTargetPage > this.currentPage) {
      return 1;
    }
    return 0;
  }

  private desktopDragTargetPageLabel(): string {
    const page = Math.max(0, Math.min(this.desktopDragTargetPage, DESKTOP_MAX_PAGES - 1));
    if (page + 1 > this.desktopPageCount()) {
      return `新建第 ${page + 1} 页`;
    }
    return `移动到第 ${page + 1} 页`;
  }

  private desktopDragTargetOccupied(): boolean {
    if (!this.desktopDragTargetVisible()) {
      return false;
    }
    return this.desktopCellOccupied(
      this.desktopDragTargetPage,
      this.desktopDragTargetCellX,
      this.desktopDragTargetCellY,
      this.draggingDesktopAppId
    );
  }

  private desktopDropIndicatorBorderColor(): string {
    return this.desktopDragTargetOccupied() ? '#FFB020' : this.displayAccentColor;
  }

  private desktopDropIndicatorFillColor(): string {
    return this.desktopDragTargetOccupied() ? '#2EFFB020' : '#264E8DF7';
  }

  private dockDragTargetVisible(): boolean {
    return this.draggingDockAppId.length > 0 &&
      this.dockDragTargetCellX >= 0 &&
      this.dockDragTargetCellY >= 0 &&
      this.desktopGridWidthVp > 0 &&
      this.desktopGridHeightVp > 0;
  }

  private dockDragTargetOccupied(): boolean {
    if (!this.dockDragTargetVisible()) {
      return false;
    }
    return this.desktopCellOccupied(this.currentPage, this.dockDragTargetCellX, this.dockDragTargetCellY);
  }

  private dockDropIndicatorBorderColor(): string {
    return this.dockDragTargetOccupied() ? '#FFB020' : this.displayAccentColor;
  }

  private dockDropIndicatorFillColor(): string {
    return this.dockDragTargetOccupied() ? '#2EFFB020' : '#224E8DF7';
  }

  private desktopDragBlockingItem(): DesktopAppGridItem | undefined {
    if (!this.desktopDragTargetVisible()) {
      return undefined;
    }
    const target = this.desktopApps.find((item: DesktopAppGridItem) => {
      return item.id !== this.draggingDesktopAppId &&
        item.page === this.desktopDragTargetPage &&
        item.cellX === this.desktopDragTargetCellX &&
        item.cellY === this.desktopDragTargetCellY;
    });
    return target === undefined ? undefined : this.normalizeDesktopItem(target);
  }

  private dockDragBlockingItem(): DesktopAppGridItem | undefined {
    if (!this.dockDragTargetVisible()) {
      return undefined;
    }
    const target = this.desktopApps.find((item: DesktopAppGridItem) => {
      return item.page === this.currentPage &&
        item.cellX === this.dockDragTargetCellX &&
        item.cellY === this.dockDragTargetCellY;
    });
    return target === undefined ? undefined : this.normalizeDesktopItem(target);
  }

  private desktopPreviewActive(item: DesktopAppGridItem): boolean {
    const normalized = this.normalizeDesktopItem(item);
    const desktopBlocking = this.desktopDragBlockingItem();
    if (desktopBlocking !== undefined && desktopBlocking.id === normalized.id) {
      return true;
    }
    const dockBlocking = this.dockDragBlockingItem();
    return dockBlocking !== undefined && dockBlocking.id === normalized.id;
  }

  private desktopPreviewOffsetX(item: DesktopAppGridItem): number {
    const blocking = this.desktopDragBlockingItem();
    if (blocking === undefined || blocking.id !== item.id) {
      return 0;
    }
    const dragged = this.desktopApps.find((candidate: DesktopAppGridItem) => candidate.id === this.draggingDesktopAppId);
    if (dragged === undefined || dragged.page !== this.currentPage) {
      return 0;
    }
    const normalizedDragged = this.normalizeDesktopItem(dragged);
    return this.desktopItemX(normalizedDragged) - this.desktopItemX(blocking);
  }

  private desktopPreviewOffsetY(item: DesktopAppGridItem): number {
    const blocking = this.desktopDragBlockingItem();
    if (blocking === undefined || blocking.id !== item.id) {
      return 0;
    }
    const dragged = this.desktopApps.find((candidate: DesktopAppGridItem) => candidate.id === this.draggingDesktopAppId);
    if (dragged === undefined || dragged.page !== this.currentPage) {
      return 0;
    }
    const normalizedDragged = this.normalizeDesktopItem(dragged);
    return this.desktopItemY(normalizedDragged) - this.desktopItemY(blocking);
  }

  private desktopDragCellWidth(): number {
    const columns = this.effectiveDesktopColumns();
    const padding = this.desktopGridPadding();
    const gap = this.desktopGridGap();
    return Math.max(1, (this.desktopGridWidthVp - (padding * 2) - (gap * (columns - 1))) / columns);
  }

  private desktopDragCellHeight(): number {
    const rows = this.effectiveDesktopRows();
    const padding = this.desktopGridPadding();
    const gap = this.desktopGridGap();
    return Math.max(1, (this.desktopGridHeightVp - (padding * 2) - (gap * (rows - 1))) / rows);
  }

  private desktopItemWidth(item: DesktopAppGridItem): number {
    const normalized = this.normalizeDesktopItem(item);
    return this.desktopDragCellWidth() * normalized.spanX + this.desktopGridGap() * Math.max(0, normalized.spanX - 1);
  }

  private desktopItemHeight(item: DesktopAppGridItem): number {
    const normalized = this.normalizeDesktopItem(item);
    return this.desktopDragCellHeight() * normalized.spanY + this.desktopGridGap() * Math.max(0, normalized.spanY - 1);
  }

  private desktopWidgetWidth(item: DesktopWidgetModel): number {
    const normalized = this.normalizeWidget(item);
    return this.desktopDragCellWidth() * normalized.spanX + this.desktopGridGap() * Math.max(0, normalized.spanX - 1);
  }

  private desktopWidgetHeight(item: DesktopWidgetModel): number {
    const normalized = this.normalizeWidget(item);
    return this.desktopDragCellHeight() * normalized.spanY + this.desktopGridGap() * Math.max(0, normalized.spanY - 1);
  }

  private desktopItemX(item: DesktopAppGridItem): number {
    const normalized = this.normalizeDesktopItem(item);
    return this.desktopGridPadding() + normalized.cellX * (this.desktopDragCellWidth() + this.desktopGridGap());
  }

  private desktopItemY(item: DesktopAppGridItem): number {
    const normalized = this.normalizeDesktopItem(item);
    return this.desktopGridPadding() + normalized.cellY * (this.desktopDragCellHeight() + this.desktopGridGap());
  }

  private desktopWidgetX(item: DesktopWidgetModel): number {
    const normalized = this.normalizeWidget(item);
    return this.desktopGridPadding() + normalized.cellX * (this.desktopDragCellWidth() + this.desktopGridGap());
  }

  private desktopWidgetY(item: DesktopWidgetModel): number {
    const normalized = this.normalizeWidget(item);
    return this.desktopGridPadding() + normalized.cellY * (this.desktopDragCellHeight() + this.desktopGridGap());
  }

  private desktopDragIndicatorX(): number {
    const padding = this.desktopGridPadding();
    return padding + (this.desktopDragTargetCellX * (this.desktopDragCellWidth() + this.desktopGridGap()));
  }

  private desktopDragIndicatorY(): number {
    const padding = this.desktopGridPadding();
    return padding + (this.desktopDragTargetCellY * (this.desktopDragCellHeight() + this.desktopGridGap()));
  }

  private dockDragIndicatorX(): number {
    const padding = this.desktopGridPadding();
    return padding + (this.dockDragTargetCellX * (this.desktopDragCellWidth() + this.desktopGridGap()));
  }

  private dockDragIndicatorY(): number {
    const padding = this.desktopGridPadding();
    return padding + (this.dockDragTargetCellY * (this.desktopDragCellHeight() + this.desktopGridGap()));
  }

  private rightWidgetDragTargetVisible(): boolean {
    return this.draggingRightWidgetId.length > 0 &&
      this.rightWidgetDragTargetPage === this.currentPage &&
      this.rightWidgetDragTargetCellX >= 0 &&
      this.rightWidgetDragTargetCellY >= 0 &&
      this.desktopGridWidthVp > 0 &&
      this.desktopGridHeightVp > 0;
  }

  private rightWidgetDragCrossPageVisible(): boolean {
    return this.draggingRightWidgetId.length > 0 &&
      this.rightWidgetDragTargetPage !== this.currentPage &&
      this.desktopGridWidthVp > 0 &&
      this.desktopGridHeightVp > 0;
  }

  private rightWidgetDragEdgeDirection(): number {
    if (this.rightWidgetDragTargetPage < this.currentPage) {
      return -1;
    }
    if (this.rightWidgetDragTargetPage > this.currentPage) {
      return 1;
    }
    return 0;
  }

  private rightWidgetDragTargetPageLabel(): string {
    const page = Math.max(0, Math.min(this.rightWidgetDragTargetPage, DESKTOP_MAX_PAGES - 1));
    if (page + 1 > this.desktopPageCount()) {
      return `小组件移动到新建第 ${page + 1} 页`;
    }
    return `小组件移动到第 ${page + 1} 页`;
  }

  private rightWidgetDragIndicatorWidth(): number {
    const selected = this.selectedRightWidget();
    const spanX = selected === undefined ? 1 : selected.spanX;
    return this.desktopDragCellWidth() * spanX + this.desktopGridGap() * Math.max(0, spanX - 1);
  }

  private rightWidgetDragIndicatorHeight(): number {
    const selected = this.selectedRightWidget();
    const spanY = selected === undefined ? 1 : selected.spanY;
    return this.desktopDragCellHeight() * spanY + this.desktopGridGap() * Math.max(0, spanY - 1);
  }

  private rightWidgetDragIndicatorX(): number {
    const padding = this.desktopGridPadding();
    return padding + (this.rightWidgetDragTargetCellX * (this.desktopDragCellWidth() + this.desktopGridGap()));
  }

  private rightWidgetDragIndicatorY(): number {
    const padding = this.desktopGridPadding();
    return padding + (this.rightWidgetDragTargetCellY * (this.desktopDragCellHeight() + this.desktopGridGap()));
  }

  private lengthToNumber(value: Length): number {
    if (typeof value === 'number') {
      return value;
    }
    const text = value.toString();
    const normalized = text.replace('vp', '').replace('px', '').replace('%', '');
    const parsed = Number(normalized);
    return Number.isFinite(parsed) ? parsed : 0;
  }

  private desktopBackdropColor(): string {
    return this.displayThemeMode === DisplayThemeMode.Dark ? '#660B0F16' : '#00000000';
  }

  private topPrimaryTextColor(): string {
    return this.displayThemeMode === DisplayThemeMode.Dark ? '#F7F7F8' : '#101827';
  }

  private topSecondaryTextColor(): string {
    return this.displayThemeMode === DisplayThemeMode.Dark ? '#9CA3AF' : '#4B5565';
  }

  private closeFloatingDesktopPanels(): void {
    this.desktopMenuVisible = false;
    this.desktopMenuPane = 'main';
    this.desktopAppMenuVisible = false;
    this.desktopAppMenuPane = 'main';
    this.dockAppMenuVisible = false;
    this.dockAppMenuPane = 'main';
    this.addDesktopAppPanelVisible = false;
    this.addRightWidgetPanelVisible = false;
    this.recentTasksVisible = false;
    this.notificationPanelVisible = false;
  }

  private captureDesktopSurfaceTouch(event: TouchEvent): void {
    if (event.type !== TouchType.Down) {
      return;
    }
    const point = this.desktopTouchPoint(event);
    if (point === undefined) {
      return;
    }
    this.desktopMenuAnchorX = point.windowX;
    this.desktopMenuAnchorY = point.windowY;
  }

  private openDesktopContextMenuAt(anchorX?: number, anchorY?: number): void {
    this.closeFloatingDesktopPanels();
    this.desktopMenuPane = 'main';
    if (anchorX !== undefined && anchorY !== undefined) {
      this.desktopMenuAnchorX = anchorX;
      this.desktopMenuAnchorY = anchorY;
    } else if (this.desktopMenuAnchorX <= 0 || this.desktopMenuAnchorY <= 0) {
      this.desktopMenuAnchorX = DESKTOP_FLOATING_MENU_SIDE_GAP_VP + this.actionMenuWidth() / 2;
      this.desktopMenuAnchorY = 96;
    }
    this.desktopMenuVisible = true;
  }

  private resetDesktopInteractionState(): void {
    this.cancelDesktopIconDrag();
    this.cancelRightWidgetDrag();
    this.cancelDockIconDrag();
    this.resetDesktopIconTouchState();
    this.resetDockIconTouchState();
    this.desktopSuppressClickAppId = '';
    this.dockSuppressClickAppId = '';
  }

  private openDesktopAppContextMenu(item: DesktopAppGridItem): void {
    this.closeFloatingDesktopPanels();
    const normalized = this.normalizeDesktopItem(item);
    this.selectedDesktopAppId = item.id;
    this.desktopAppMenuItemId = item.id;
    this.desktopAppMenuAnchorX = this.desktopGridWindowLeftVp() +
      this.desktopItemX(normalized) +
      this.desktopItemWidth(normalized) / 2;
    this.desktopAppMenuAnchorY = this.desktopGridWindowTopVp() +
      this.desktopItemY(normalized) +
      this.desktopItemHeight(normalized) * 0.62;
    this.desktopAppMenuPane = 'main';
    this.desktopAppMenuVisible = true;
  }

  private openDockAppContextMenu(app: DockAppModel): void {
    this.closeFloatingDesktopPanels();
    this.dockAppMenuAppId = app.id;
    const dockAnchor = this.dockAppAnchor(app.id);
    this.dockAppMenuAnchorX = dockAnchor.x;
    this.dockAppMenuAnchorY = dockAnchor.y;
    this.dockAppMenuPane = 'main';
    this.dockAppMenuVisible = true;
  }

  private openAddDesktopAppPanel(): void {
    this.closeAppDrawer();
    this.desktopMenuVisible = false;
    this.recentTasksVisible = false;
    this.notificationPanelVisible = false;
    this.addRightWidgetPanelVisible = false;
    this.addDesktopAppPanelVisible = true;
  }

  private openRightWidgetPicker(keepEditorOpen: boolean): void {
    this.closeAppDrawer();
    this.desktopMenuVisible = false;
    this.desktopAppMenuVisible = false;
    this.dockAppMenuVisible = false;
    this.addDesktopAppPanelVisible = false;
    this.recentTasksVisible = false;
    this.notificationPanelVisible = false;
    if (!keepEditorOpen) {
      this.rightWidgetEditMode = false;
      this.selectedRightWidgetId = '';
      this.cancelRightWidgetDrag();
      this.cancelRightWidgetEditorAutoHide();
      this.rightWidgetEditorHidden = false;
    } else {
      this.showRightWidgetEditorPanel();
    }
    this.addRightWidgetPanelVisible = true;
  }

  private toggleRightWidgetEditMode(): void {
    if (this.rightWidgetEditMode) {
      this.finishRightWidgetEditMode();
      return;
    }
    const first = this.currentPageWidgets()[0] ?? this.widgets[0];
    this.enterRightWidgetEditMode(first?.id ?? '');
  }

  private enterRightWidgetEditMode(widgetId: string = ''): void {
    this.desktopEditMode = false;
    this.resetDesktopInteractionState();
    this.addDesktopAppPanelVisible = false;
    this.addRightWidgetPanelVisible = false;
    this.desktopMenuVisible = false;
    this.desktopAppMenuVisible = false;
    this.dockAppMenuVisible = false;
    if (!this.rightWidgetEditMode) {
      this.desktopDockVisibleBeforeEdit = this.dockVisible;
    }
    this.rightWidgetEditMode = true;
    this.dockVisible = false;
    this.selectedRightWidgetId = widgetId;
    this.rightWidgetEditorHidden = false;
    this.scheduleRightWidgetEditorAutoHide();
    this.showDesktopStatus('右侧面板编辑模式');
  }

  private finishRightWidgetEditMode(): void {
    this.cancelRightWidgetDrag();
    this.cancelRightWidgetEditorAutoHide();
    this.rightWidgetEditMode = false;
    this.selectedRightWidgetId = '';
    this.rightWidgetEditorHidden = false;
    this.addRightWidgetPanelVisible = false;
    this.dockVisible = this.desktopDockEnabled && this.desktopDockVisibleBeforeEdit;
    this.persistCurrentLayout();
    this.showDesktopStatus('右侧面板已保存');
  }

  private showRightWidgetEditorPanel(): void {
    if (!this.rightWidgetEditMode) {
      return;
    }
    this.rightWidgetEditorHidden = false;
    this.scheduleRightWidgetEditorAutoHide();
  }

  private hideRightWidgetEditorPanelTemporarily(): void {
    this.cancelRightWidgetEditorAutoHide();
    if (this.rightWidgetEditMode) {
      this.rightWidgetEditorHidden = true;
    }
  }

  private scheduleRightWidgetEditorAutoHide(): void {
    this.cancelRightWidgetEditorAutoHide();
    this.rightWidgetEditorAutoHideTimer = setTimeout(() => {
      if (this.rightWidgetEditMode && this.draggingRightWidgetId.length === 0 && !this.addRightWidgetPanelVisible) {
        this.rightWidgetEditorHidden = true;
      }
      this.rightWidgetEditorAutoHideTimer = -1;
    }, RIGHT_WIDGET_EDITOR_AUTO_HIDE_DELAY_MS);
  }

  private cancelRightWidgetEditorAutoHide(): void {
    if (this.rightWidgetEditorAutoHideTimer >= 0) {
      clearTimeout(this.rightWidgetEditorAutoHideTimer);
      this.rightWidgetEditorAutoHideTimer = -1;
    }
  }

  private toggleDesktopEditMode(): void {
    this.desktopEditMode = !this.desktopEditMode;
    if (this.desktopEditMode) {
      this.rightWidgetEditMode = false;
      this.selectedRightWidgetId = '';
      this.rightWidgetEditorHidden = false;
      this.cancelRightWidgetEditorAutoHide();
      this.cancelRightWidgetDrag();
      this.resetDesktopInteractionState();
      this.addDesktopAppPanelVisible = false;
      this.addRightWidgetPanelVisible = false;
      this.desktopMenuVisible = false;
      this.desktopAppMenuVisible = false;
      this.dockAppMenuVisible = false;
      this.desktopDockVisibleBeforeEdit = this.dockVisible;
      this.dockVisible = false;
      const first = this.currentPageApps()[0];
      this.selectedDesktopAppId = first?.id ?? '';
      this.showDesktopStatus('桌面编辑模式');
      return;
    }
    this.finishDesktopEditMode();
  }

  private finishDesktopEditMode(): void {
    this.resetDesktopInteractionState();
    this.desktopEditMode = false;
    this.selectedDesktopAppId = '';
    this.closeFloatingDesktopPanels();
    this.dockVisible = this.desktopDockEnabled && this.desktopDockVisibleBeforeEdit;
    this.persistCurrentLayout();
    this.showDesktopStatus('桌面布局已保存');
  }

  private refreshDesktopCatalog(): void {
    this.loadAppCatalog(false);
    this.showDesktopStatus('应用列表已刷新');
  }

  private resetDesktopLayout(): void {
    const sourceApps = this.catalogApps.length > 0 ? this.catalogApps : HOME_STATE.dockApps;
    this.desktopApps = this.desktopGridFromCatalog(sourceApps, Math.max(16, sourceApps.length));
    this.widgets = HOME_STATE.widgets;
    this.currentPage = 0;
    this.desktopHomePage = 0;
    this.desktopPageCountValue = Math.max(1, this.maxDesktopPage() + 1);
    this.reservedEmptyDesktopPages = '';
    this.selectedDesktopAppId = '';
    this.migrateDefaultRightWidgetPlacement();
    this.reflowDesktopAppsForGrid();
    this.persistCurrentLayout();
    this.showDesktopStatus('桌面已重置');
  }

  private setCurrentDesktopPageAsHome(): void {
    this.desktopHomePage = Math.max(0, Math.min(this.currentPage, this.desktopPageCount() - 1));
    this.persistCurrentLayout();
    this.showDesktopStatus(`已设为主页: 第 ${this.desktopHomePage + 1} 页`);
  }

  private adjustDesktopGridColumns(delta: number): void {
    if (this.desktopLayoutMode === SmartDockLayoutMode.Tablet) {
      const bounds = this.tabletGridBounds();
      this.tabletDesktopColumns = Math.max(bounds.minColumns, Math.min(bounds.maxColumns, this.boundedTabletColumns() + delta));
    } else {
      this.desktopColumns = Math.max(3, Math.min(5, this.effectiveDesktopColumns() + delta));
    }
    this.reflowDesktopAppsForGrid();
    this.persistDesktopVisualSettings();
    this.persistCurrentLayout();
    this.showDesktopStatus(`桌面网格 ${this.effectiveDesktopColumns()} x ${this.effectiveDesktopRows()}`);
  }

  private setDesktopGridColumns(value: number): void {
    this.adjustDesktopGridColumns(value - this.effectiveDesktopColumns());
  }

  private adjustDesktopGridRows(delta: number): void {
    if (this.desktopLayoutMode === SmartDockLayoutMode.Tablet) {
      const bounds = this.tabletGridBounds();
      this.tabletDesktopRows = Math.max(bounds.minRows, Math.min(bounds.maxRows, this.boundedTabletRows() + delta));
    } else {
      this.desktopRows = Math.max(3, Math.min(7, this.effectiveDesktopRows() + delta));
    }
    this.reflowDesktopAppsForGrid();
    this.persistDesktopVisualSettings();
    this.persistCurrentLayout();
    this.showDesktopStatus(`桌面网格 ${this.effectiveDesktopColumns()} x ${this.effectiveDesktopRows()}`);
  }

  private setDesktopGridRows(value: number): void {
    this.adjustDesktopGridRows(value - this.effectiveDesktopRows());
  }

  private adjustDesktopIconSize(delta: number): void {
    this.desktopIconSizeVp = Math.max(48, Math.min(96, Math.round(this.desktopIconSizeVp + delta)));
    this.persistDesktopVisualSettings();
    this.persistCurrentLayout();
    this.showDesktopStatus(`图标大小 ${Math.round(this.desktopIconSizeVp)}vp`);
  }

  private setDesktopIconSizePreset(value: number, label: string): void {
    this.desktopIconSizeVp = Math.max(48, Math.min(96, Math.round(value)));
    this.persistDesktopVisualSettings();
    this.persistCurrentLayout();
    this.showDesktopStatus(`图标大小: ${label}`);
  }

  private adjustDesktopLabelSize(delta: number): void {
    this.desktopLabelSizeSp = Math.max(10, Math.min(20, Math.round(this.desktopLabelSizeSp + delta)));
    this.persistDesktopVisualSettings();
    this.persistCurrentLayout();
    this.showDesktopStatus(`标签字号 ${Math.round(this.desktopLabelSizeSp)}sp`);
  }

  private setDesktopLabelSizePreset(value: number, label: string): void {
    this.desktopLabelSizeSp = Math.max(10, Math.min(20, Math.round(value)));
    this.persistDesktopVisualSettings();
    this.persistCurrentLayout();
    this.showDesktopStatus(`标签字号: ${label}`);
  }

  private addDesktopLayoutPage(): void {
    const count = this.desktopPageCount();
    if (count >= DESKTOP_MAX_PAGES) {
      this.showDesktopStatus('桌面页已达上限');
      return;
    }
    const nextPage = count;
    const reservedPages = this.reservedDesktopPageList();
    reservedPages.push(nextPage);
    this.reservedEmptyDesktopPages = this.serializeReservedDesktopPages(reservedPages);
    this.desktopPageCountValue = count + 1;
    this.currentPage = nextPage;
    this.selectedDesktopAppId = '';
    this.persistCurrentLayout();
    this.showDesktopStatus(`已添加第 ${nextPage + 1} 页`);
  }

  private deleteCurrentDesktopLayoutPage(): void {
    const count = this.desktopPageCount();
    if (count <= 1) {
      this.showDesktopStatus('至少保留一个桌面页');
      return;
    }
    const removedPage = this.currentPage;
    if (this.pageHasDesktopContent(removedPage)) {
      this.showDesktopStatus('请先移走当前页内容');
      return;
    }
    this.desktopApps = this.desktopApps.map((item: DesktopAppGridItem): DesktopAppGridItem => {
      if (item.page <= removedPage) {
        return item;
      }
      return {
        id: item.id,
        appKey: item.appKey,
        page: item.page - 1,
        cellX: item.cellX,
        cellY: item.cellY,
        spanX: item.spanX,
        spanY: item.spanY
      };
    });
    this.widgets = this.widgets.map((item: DesktopWidgetModel): DesktopWidgetModel => {
      if (item.page <= removedPage) {
        return item;
      }
      return this.copyRightWidget(item, item.page - 1, item.cellX, item.cellY, item.spanX, item.spanY,
        this.widgetOpacity(item), this.widgetCornerRadius(item), this.isRightWidgetLocked(item));
    });
    const shiftedReservedPages = this.reservedDesktopPageList()
      .filter((page: number) => page !== removedPage)
      .map((page: number) => page > removedPage ? page - 1 : page);
    this.reservedEmptyDesktopPages = this.serializeReservedDesktopPages(shiftedReservedPages);
    this.desktopPageCountValue = Math.max(1, count - 1);
    if (this.desktopHomePage === removedPage) {
      this.desktopHomePage = Math.max(0, Math.min(removedPage, this.desktopPageCountValue - 1));
    } else if (this.desktopHomePage > removedPage) {
      this.desktopHomePage -= 1;
    }
    this.currentPage = Math.max(0, Math.min(removedPage, this.desktopPageCountValue - 1));
    this.selectedDesktopAppId = '';
    this.persistCurrentLayout();
    this.showDesktopStatus('已删除空白页');
  }

  private chooseDesktopWallpaper(): void {
    const picker = new HarmonyWallpaperPickerPort();
    picker.selectImage().then((uri: string) => {
      if (uri.length === 0) {
        this.showDesktopStatus('已取消选择壁纸');
        return;
      }
      this.applyWallpaperUriForCurrentMode(uri);
      this.persistDesktopWallpaper();
      this.showDesktopStatus('壁纸已更新');
    }).catch(() => {
      this.showDesktopStatus('当前系统镜像无法打开壁纸选择器');
    });
  }

  private resetDesktopWallpaper(): void {
    this.applyWallpaperUriForCurrentMode('');
    this.persistDesktopWallpaper();
    this.showDesktopStatus('壁纸已重置');
  }

  private openSystemDisplaySettings(): void {
    const context = this.hostContext();
    if (context === undefined) {
      this.showDesktopStatus('显示设置不可用');
      return;
    }
    const settingsPort = new HarmonySystemSettingsPort(context);
    settingsPort.openDisplaySettings().then((opened: boolean) => {
      if (!opened) {
        this.showDesktopStatus('当前系统镜像无法打开显示设置');
      }
    }).catch(() => {
      this.showDesktopStatus('当前系统镜像无法打开显示设置');
    });
  }

  private openApplicationDetails(app: DockAppModel): void {
    const context = this.hostContext();
    if (context === undefined) {
      this.showDesktopStatus('应用管理不可用');
      return;
    }
    const settingsPort = new HarmonySystemSettingsPort(context);
    settingsPort.openApplicationDetails(app.bundleName).then((opened: boolean) => {
      if (!opened) {
        this.showDesktopStatus(`无法打开 ${app.name} 的应用管理`);
      }
    }).catch(() => {
      this.showDesktopStatus(`无法打开 ${app.name} 的应用管理`);
    });
  }

  private toggleOrientationLock(): void {
    this.lockLandscape = !this.lockLandscape;
    this.persistOrientationLock();
    this.applyOrientationLock(true);
  }

  private applyOrientationLock(showStatus: boolean): void {
    if (showStatus) {
      this.showDesktopStatus(this.lockLandscape ? '已锁定横屏布局' : '已解除横屏布局锁定');
    }
  }

  private persistOrientationLock(): void {
    const context = this.hostContext();
    if (context === undefined) {
      return;
    }
    this.settingsStore.load(context).then((settings: SmartDockSettings) => {
      settings.lockLandscape = this.lockLandscape;
      this.settingsStore.save(context, settings).catch(() => {
      });
    }).catch(() => {
    });
  }

  private desktopGridFromCatalog(apps: DockAppModel[], maxCount: number = 16): DesktopAppGridItem[] {
    const safeColumns = this.effectiveDesktopColumns();
    const safeRows = this.effectiveDesktopRows();
    const pageSize = Math.max(1, safeColumns * safeRows);
    return apps.slice(0, maxCount).map((item: DockAppModel, index: number): DesktopAppGridItem => {
      const offset = index % pageSize;
      return {
        id: `app:${item.id}`,
        appKey: item.id,
        page: Math.floor(index / pageSize),
        cellX: offset % safeColumns,
        cellY: Math.floor(offset / safeColumns),
        spanX: 1,
        spanY: 1
      };
    });
  }

  private addAppToDesktop(app: DockAppModel): void {
    const appKey = app.id;
    const existing = this.desktopApps.find((item: DesktopAppGridItem) => {
      return item.appKey === appKey || item.appKey === app.bundleName;
    });
    if (existing !== undefined) {
      this.currentPage = existing.page;
      this.selectedDesktopAppId = existing.id;
      this.desktopEditMode = true;
      this.showDesktopStatus(`${app.name} 已在桌面`);
      return;
    }

    const cell = this.findAvailableDesktopCell(this.currentPage) ??
      this.findAvailableDesktopCell(this.maxDesktopPage() + 1);
    if (cell === undefined) {
      return;
    }

    const item: DesktopAppGridItem = {
      id: `app:${app.id}`,
      appKey,
      page: cell.page,
      cellX: cell.cellX,
      cellY: cell.cellY,
      spanX: 1,
      spanY: 1
    };
    this.desktopApps = this.desktopApps.concat([item]);
    this.currentPage = cell.page;
    this.selectedDesktopAppId = item.id;
    this.desktopEditMode = true;
    this.persistCurrentLayout();
    this.showDesktopStatus(`已添加到桌面: ${app.name}`);
  }

  private addRightWidget(provider: RightWidgetProviderModel): void {
    const columns = this.effectiveDesktopColumns();
    const rows = this.effectiveDesktopRows();
    const spanX = Math.max(1, Math.min(provider.spanX, columns));
    const spanY = Math.max(1, Math.min(provider.spanY, rows));
    const cell = this.findAvailableDesktopCell(this.currentPage, '', spanX, spanY) ??
      this.findAvailableDesktopCell(this.maxDesktopPage() + 1, '', spanX, spanY);
    if (cell === undefined) {
      this.showDesktopStatus('右侧小组件面板已满');
      return;
    }

    const item: DesktopWidgetModel = {
      id: `widget:${provider.id}:${Date.now()}`,
      provider: provider.id,
      title: provider.title,
      subtitle: provider.subtitle,
      page: cell.page,
      cellX: cell.cellX,
      cellY: cell.cellY,
      spanX,
      spanY,
      defaultSpanX: spanX,
      defaultSpanY: spanY,
      opacity: 0.9,
      cornerRadiusVp: 20,
      locked: false,
      accent: provider.accent
    };
    this.widgets = this.widgets.concat([item]);
    this.currentPage = cell.page;
    this.selectedRightWidgetId = item.id;
    this.addRightWidgetPanelVisible = false;
    this.enterRightWidgetEditMode(item.id);
    this.persistCurrentLayout();
    this.showDesktopStatus(`已添加小组件: ${provider.title}`);
  }

  private updateRightWidgetItem(nextItem: DesktopWidgetModel): void {
    const normalized = this.normalizeWidget(nextItem);
    this.widgets = this.widgets.map((item: DesktopWidgetModel): DesktopWidgetModel => {
      return item.id === normalized.id ? normalized : item;
    });
    this.selectedRightWidgetId = normalized.id;
    this.persistCurrentLayout();
    this.scheduleRightWidgetEditorAutoHide();
  }

  private setSelectedRightWidgetOpacity(value: number): void {
    const selected = this.selectedRightWidget();
    if (selected === undefined) {
      return;
    }
    this.updateRightWidgetItem(this.copyRightWidget(selected, selected.page, selected.cellX, selected.cellY,
      selected.spanX, selected.spanY, Math.max(0.2, Math.min(1, value)), this.widgetCornerRadius(selected),
      this.isRightWidgetLocked(selected)));
  }

  private setSelectedRightWidgetCorner(value: number): void {
    const selected = this.selectedRightWidget();
    if (selected === undefined) {
      return;
    }
    this.updateRightWidgetItem(this.copyRightWidget(selected, selected.page, selected.cellX, selected.cellY,
      selected.spanX, selected.spanY, this.widgetOpacity(selected), Math.max(0, Math.min(36, Math.round(value))),
      this.isRightWidgetLocked(selected)));
  }

  private applySelectedRightWidgetPreset(spanX: number, spanY: number): void {
    const selected = this.selectedRightWidget();
    if (selected === undefined || this.isRightWidgetLocked(selected)) {
      return;
    }
    const columns = this.effectiveDesktopColumns();
    const rows = this.effectiveDesktopRows();
    const targetSpanX = Math.max(1, Math.min(spanX, columns));
    const targetSpanY = Math.max(1, Math.min(spanY, rows));
    const targetX = Math.max(0, Math.min(selected.cellX, columns - targetSpanX));
    const targetY = Math.max(0, Math.min(selected.cellY, rows - targetSpanY));
    if (this.desktopRectOccupied(selected.page, targetX, targetY, targetSpanX, targetSpanY, selected.id)) {
      this.showDesktopStatus('当前位置放不下这个尺寸');
      return;
    }
    this.updateRightWidgetItem(this.copyRightWidget(selected, selected.page, targetX, targetY, targetSpanX,
      targetSpanY, this.widgetOpacity(selected), this.widgetCornerRadius(selected), this.isRightWidgetLocked(selected)));
  }

  private resetSelectedRightWidgetSize(): void {
    const selected = this.selectedRightWidget();
    if (selected === undefined || this.isRightWidgetLocked(selected)) {
      return;
    }
    const defaultSpanX = selected.defaultSpanX ?? selected.spanX;
    const defaultSpanY = selected.defaultSpanY ?? selected.spanY;
    this.applySelectedRightWidgetPreset(defaultSpanX, defaultSpanY);
  }

  private toggleSelectedRightWidgetLock(): void {
    const selected = this.selectedRightWidget();
    if (selected === undefined) {
      return;
    }
    this.updateRightWidgetItem(this.copyRightWidget(selected, selected.page, selected.cellX, selected.cellY,
      selected.spanX, selected.spanY, this.widgetOpacity(selected), this.widgetCornerRadius(selected),
      !this.isRightWidgetLocked(selected)));
    this.showDesktopStatus(this.isRightWidgetLocked(selected) ? '小组件已解除锁定' : '小组件已锁定');
  }

  private removeSelectedRightWidget(): void {
    const selected = this.selectedRightWidget();
    if (selected === undefined) {
      return;
    }
    this.widgets = this.widgets.filter((item: DesktopWidgetModel) => item.id !== selected.id);
    this.selectedRightWidgetId = this.currentPageWidgets()[0]?.id ?? '';
    this.persistCurrentLayout();
    this.showDesktopStatus(`已移除小组件: ${selected.title}`);
    if (this.widgets.length === 0) {
      this.cancelRightWidgetEditorAutoHide();
      this.rightWidgetEditMode = false;
      this.rightWidgetEditorHidden = false;
      this.dockVisible = this.desktopDockEnabled && this.desktopDockVisibleBeforeEdit;
    }
  }

  private pinDockAppToDesktopAtCell(app: DockAppModel, target: DesktopCellPosition): boolean {
    const appKey = app.id;
    const existing = this.desktopApps.find((item: DesktopAppGridItem) => {
      return item.appKey === appKey || item.appKey === app.bundleName;
    });
    if (existing !== undefined) {
      const moved = this.moveDesktopAppToCell(existing.id, target.page, target.cellX, target.cellY);
      this.currentPage = target.page;
      this.selectedDesktopAppId = existing.id;
      this.showDesktopStatus(moved ? `${app.name} 已移动到桌面` : `${app.name} 已在桌面`);
      return true;
    }

    let cell: DesktopCellPosition | undefined = target;
    if (this.desktopCellOccupied(target.page, target.cellX, target.cellY)) {
      cell = this.findAvailableDesktopCell(target.page) ?? this.findAvailableDesktopCell(this.maxDesktopPage() + 1);
    }
    if (cell === undefined) {
      this.showDesktopStatus('桌面已满');
      return false;
    }

    const item: DesktopAppGridItem = {
      id: `app:${app.id}`,
      appKey,
      page: cell.page,
      cellX: cell.cellX,
      cellY: cell.cellY,
      spanX: 1,
      spanY: 1
    };
    this.desktopApps = this.desktopApps.concat([item]);
    this.currentPage = cell.page;
    this.selectedDesktopAppId = item.id;
    this.persistCurrentLayout();
    this.showDesktopStatus(`已添加到桌面: ${app.name}`);
    return true;
  }

  private addDesktopAppKeyToDock(appKey: string, insertIndex?: number): void {
    const app = this.appForKey(appKey);
    if (app === undefined) {
      this.showDesktopStatus('应用不可用');
      return;
    }
    const wasAlreadyPinned = this.dockApps.some((item: DockAppModel) => {
      return item.id === app.id || item.bundleName === app.bundleName;
    });
    const dockApp: DockAppModel = {
      id: app.id,
      name: app.name,
      bundleName: app.bundleName,
      abilityName: app.abilityName,
      moduleName: app.moduleName,
      userId: app.userId,
      accent: app.accent,
      pinned: true,
      running: app.running
    };
    const remaining = this.dockApps.filter((item: DockAppModel) => {
      return item.id !== app.id && item.bundleName !== app.bundleName;
    });
    if (insertIndex === undefined) {
      this.dockApps = remaining.concat([dockApp]);
    } else {
      const safeIndex = Math.max(0, Math.min(Math.round(insertIndex), remaining.length));
      this.dockApps = remaining.slice(0, safeIndex).concat([dockApp]).concat(remaining.slice(safeIndex));
    }
    this.persistCurrentLayout();
    this.showDesktopStatus(wasAlreadyPinned ? `${app.name} 已移到 Dock` : `已添加到 Dock: ${app.name}`);
  }

  private removeDockApp(appId: string): void {
    const app = this.dockApps.find((item: DockAppModel) => item.id === appId);
    if (app === undefined) {
      return;
    }
    this.dockApps = this.dockApps.filter((item: DockAppModel) => item.id !== appId);
    this.persistCurrentLayout();
    this.showDesktopStatus(`已从 Dock 移除: ${app.name}`);
  }

  private removeSelectedDesktopApp(): void {
    const selected = this.selectedDesktopApp();
    if (selected === undefined) {
      return;
    }
    const name = this.appForKey(selected.appKey)?.name ?? selected.appKey;
    this.desktopApps = this.desktopApps.filter((item: DesktopAppGridItem) => item.id !== selected.id);
    this.selectedDesktopAppId = '';
    this.persistCurrentLayout();
    this.showDesktopStatus(`已从桌面移除: ${name}`);
  }

  private clearDesktopIconLongPressTimer(): void {
    if (this.desktopIconLongPressTimer >= 0) {
      clearTimeout(this.desktopIconLongPressTimer);
      this.desktopIconLongPressTimer = -1;
    }
  }

  private resetDesktopIconTouchState(): void {
    this.clearDesktopIconLongPressTimer();
    this.desktopIconTouchAppId = '';
    this.desktopIconTouchDownX = 0;
    this.desktopIconTouchDownY = 0;
    this.desktopIconTouchLastX = 0;
    this.desktopIconTouchLastY = 0;
    this.desktopIconTouchMoved = false;
    this.desktopIconLongPressArmed = false;
    this.desktopDragArmedAppId = '';
    this.desktopDragOverDock = false;
  }

  private desktopTouchPoint(event: TouchEvent): TouchObject | undefined {
    if (event.changedTouches.length > 0) {
      return event.changedTouches[0];
    }
    if (event.touches.length > 0) {
      return event.touches[0];
    }
    return undefined;
  }

  private handleDesktopIconTouch(item: DesktopAppGridItem, event: TouchEvent): void {
    const point = this.desktopTouchPoint(event);
    if (point === undefined) {
      return;
    }
    if (event.type === TouchType.Down) {
      this.handleDesktopIconTouchDown(item, point);
      return;
    }
    if (this.desktopIconTouchAppId !== item.id) {
      return;
    }
    if (event.type === TouchType.Move) {
      this.handleDesktopIconTouchMove(item, point);
      return;
    }
    if (event.type === TouchType.Up) {
      this.handleDesktopIconTouchUp(item, point);
      return;
    }
    if (event.type === TouchType.Cancel) {
      this.cancelDesktopIconDrag();
      this.resetDesktopIconTouchState();
    }
  }

  private handleDesktopIconTouchDown(item: DesktopAppGridItem, point: TouchObject): void {
    this.resetDesktopIconTouchState();
    this.desktopIconTouchAppId = item.id;
    this.desktopIconTouchDownX = point.windowX;
    this.desktopIconTouchDownY = point.windowY;
    this.desktopIconTouchLastX = point.windowX;
    this.desktopIconTouchLastY = point.windowY;
    this.desktopIconTouchMoved = false;
    this.desktopIconLongPressArmed = this.desktopEditMode;
    if (this.desktopEditMode) {
      this.selectedDesktopAppId = item.id;
      this.desktopDragArmedAppId = item.id;
      return;
    }
    this.desktopIconLongPressTimer = setTimeout(() => {
      if (this.desktopIconTouchAppId === item.id && !this.desktopIconTouchMoved && this.draggingDesktopAppId.length === 0) {
        this.desktopIconLongPressArmed = true;
        this.desktopDragArmedAppId = item.id;
        this.selectedDesktopAppId = item.id;
        this.desktopSuppressClickAppId = item.id;
      }
    }, DESKTOP_ICON_LONG_PRESS_MS);
  }

  private handleDesktopIconTouchMove(item: DesktopAppGridItem, point: TouchObject): void {
    const offsetX = point.windowX - this.desktopIconTouchDownX;
    const offsetY = point.windowY - this.desktopIconTouchDownY;
    this.desktopIconTouchLastX = point.windowX;
    this.desktopIconTouchLastY = point.windowY;
    const distance = Math.sqrt(offsetX * offsetX + offsetY * offsetY);
    if (distance > DESKTOP_ICON_DRAG_SLOP_VP) {
      this.desktopIconTouchMoved = true;
      if (!this.desktopIconLongPressArmed && !this.desktopEditMode) {
        this.clearDesktopIconLongPressTimer();
        return;
      }
    }
    if ((this.desktopIconLongPressArmed || this.desktopEditMode) && distance > DESKTOP_ICON_DRAG_SLOP_VP) {
      if (this.draggingDesktopAppId !== item.id) {
        this.startDesktopIconDrag(item);
      }
      this.updateDesktopIconDragFromOffset(item, offsetX, offsetY, point);
      this.desktopSuppressClickAppId = item.id;
    }
  }

  private handleDesktopIconTouchUp(item: DesktopAppGridItem, point: TouchObject): void {
    this.clearDesktopIconLongPressTimer();
    const offsetX = point.windowX - this.desktopIconTouchDownX;
    const offsetY = point.windowY - this.desktopIconTouchDownY;
    const distance = Math.sqrt(offsetX * offsetX + offsetY * offsetY);
    if (this.draggingDesktopAppId === item.id) {
      this.finishDesktopIconDragFromOffset(item, offsetX, offsetY, point);
      this.resetDesktopIconTouchState();
      this.desktopSuppressClickAppId = item.id;
      return;
    }
    if ((this.desktopIconLongPressArmed || this.desktopEditMode) && distance > DESKTOP_ICON_DRAG_SLOP_VP) {
      this.startDesktopIconDrag(item);
      this.updateDesktopIconDragFromOffset(item, offsetX, offsetY, point);
      this.finishDesktopIconDragFromOffset(item, offsetX, offsetY, point);
      this.resetDesktopIconTouchState();
      this.desktopSuppressClickAppId = item.id;
      return;
    }
    if (this.desktopIconLongPressArmed && !this.desktopIconTouchMoved) {
      this.openDesktopAppContextMenu(item);
      this.desktopSuppressClickAppId = item.id;
    }
    this.resetDesktopIconTouchState();
  }

  private clearDockIconLongPressTimer(): void {
    if (this.dockIconLongPressTimer >= 0) {
      clearTimeout(this.dockIconLongPressTimer);
      this.dockIconLongPressTimer = -1;
    }
  }

  private resetDockIconTouchState(): void {
    this.clearDockIconLongPressTimer();
    this.dockIconTouchAppId = '';
    this.dockIconTouchDownX = 0;
    this.dockIconTouchDownY = 0;
    this.dockIconTouchMoved = false;
    this.dockIconLongPressArmed = false;
    this.dockDragArmedAppId = '';
    this.cancelDockIconDrag();
  }

  private handleDockIconTouch(app: DockAppModel, event: TouchEvent): void {
    const point = this.desktopTouchPoint(event);
    if (point === undefined) {
      return;
    }
    if (event.type === TouchType.Down) {
      this.handleDockIconTouchDown(app, point);
      return;
    }
    if (this.dockIconTouchAppId !== app.id) {
      return;
    }
    if (event.type === TouchType.Move) {
      this.handleDockIconTouchMove(app, point);
      return;
    }
    if (event.type === TouchType.Up) {
      this.handleDockIconTouchUp(app, point);
      return;
    }
    if (event.type === TouchType.Cancel) {
      this.resetDockIconTouchState();
    }
  }

  private handleDockIconTouchDown(app: DockAppModel, point: TouchObject): void {
    this.resetDockIconTouchState();
    this.dockIconTouchAppId = app.id;
    this.dockIconTouchDownX = point.windowX;
    this.dockIconTouchDownY = point.windowY;
    this.dockIconTouchMoved = false;
    this.dockIconLongPressArmed = false;
    this.dockIconLongPressTimer = setTimeout(() => {
      if (this.dockIconTouchAppId === app.id && !this.dockIconTouchMoved && this.draggingDockAppId.length === 0) {
        this.dockIconLongPressArmed = true;
        this.dockDragArmedAppId = app.id;
        this.dockSuppressClickAppId = app.id;
      }
    }, DESKTOP_ICON_LONG_PRESS_MS);
  }

  private handleDockIconTouchMove(app: DockAppModel, point: TouchObject): void {
    const offsetX = point.windowX - this.dockIconTouchDownX;
    const offsetY = point.windowY - this.dockIconTouchDownY;
    const distance = Math.sqrt(offsetX * offsetX + offsetY * offsetY);
    if (distance > DESKTOP_ICON_DRAG_SLOP_VP) {
      this.dockIconTouchMoved = true;
      if (!this.dockIconLongPressArmed) {
        this.clearDockIconLongPressTimer();
        return;
      }
    }
    if (this.dockIconLongPressArmed && distance > DESKTOP_ICON_DRAG_SLOP_VP) {
      if (this.draggingDockAppId !== app.id) {
        this.startDockIconDrag(app);
      }
      this.updateDockIconDrag(app, offsetX, offsetY, point);
      this.dockSuppressClickAppId = app.id;
    }
  }

  private handleDockIconTouchUp(app: DockAppModel, point: TouchObject): void {
    this.clearDockIconLongPressTimer();
    const offsetX = point.windowX - this.dockIconTouchDownX;
    const offsetY = point.windowY - this.dockIconTouchDownY;
    const distance = Math.sqrt(offsetX * offsetX + offsetY * offsetY);
    if (this.draggingDockAppId === app.id) {
      this.finishDockIconDrag(app, point);
      this.resetDockIconTouchState();
      this.dockSuppressClickAppId = app.id;
      return;
    }
    if (this.dockIconLongPressArmed && distance > DESKTOP_ICON_DRAG_SLOP_VP) {
      this.startDockIconDrag(app);
      this.updateDockIconDrag(app, offsetX, offsetY, point);
      this.finishDockIconDrag(app, point);
      this.resetDockIconTouchState();
      this.dockSuppressClickAppId = app.id;
      return;
    }
    if (this.dockIconLongPressArmed && !this.dockIconTouchMoved) {
      this.openDockAppContextMenu(app);
      this.dockSuppressClickAppId = app.id;
    }
    this.resetDockIconTouchState();
  }

  private startDockIconDrag(app: DockAppModel): void {
    this.closeFloatingDesktopPanels();
    this.draggingDockAppId = app.id;
    this.dockDragArmedAppId = '';
    this.dockDragOffsetX = 0;
    this.dockDragOffsetY = 0;
    const target = this.desktopCellFromWindowPoint(this.dockIconTouchDownX, this.dockIconTouchDownY);
    this.dockDragTargetCellX = target.cellX;
    this.dockDragTargetCellY = target.cellY;
    this.showDesktopStatus('拖到桌面固定应用');
  }

  private updateDockIconDrag(app: DockAppModel, offsetX: number, offsetY: number, point: TouchObject): void {
    if (this.draggingDockAppId !== app.id) {
      return;
    }
    this.dockDragOffsetX = offsetX;
    this.dockDragOffsetY = offsetY;
    const target = this.desktopCellFromWindowPoint(point.windowX, point.windowY);
    this.dockDragTargetCellX = target.cellX;
    this.dockDragTargetCellY = target.cellY;
  }

  private updateDockIconDragFromOffset(app: DockAppModel, offsetX: number, offsetY: number): void {
    if (this.draggingDockAppId !== app.id) {
      return;
    }
    this.dockDragOffsetX = offsetX;
    this.dockDragOffsetY = offsetY;
    const target = this.desktopCellFromWindowPoint(this.dockIconTouchDownX + offsetX, this.dockIconTouchDownY + offsetY);
    this.dockDragTargetCellX = target.cellX;
    this.dockDragTargetCellY = target.cellY;
  }

  private finishDockIconDrag(app: DockAppModel, point: TouchObject): void {
    if (this.draggingDockAppId !== app.id) {
      return;
    }
    if (!this.isPointNearDesktopGrid(point.windowX, point.windowY)) {
      this.cancelDockIconDrag();
      return;
    }
    const target = this.desktopCellFromWindowPoint(point.windowX, point.windowY);
    this.pinDockAppToDesktopAtCell(app, target);
    this.cancelDockIconDrag();
  }

  private finishDockIconDragFromOffset(app: DockAppModel, offsetX: number, offsetY: number): void {
    if (this.draggingDockAppId !== app.id) {
      return;
    }
    const windowX = this.dockIconTouchDownX + offsetX;
    const windowY = this.dockIconTouchDownY + offsetY;
    if (!this.isPointNearDesktopGrid(windowX, windowY)) {
      this.cancelDockIconDrag();
      return;
    }
    const target = this.desktopCellFromWindowPoint(windowX, windowY);
    this.pinDockAppToDesktopAtCell(app, target);
    this.cancelDockIconDrag();
  }

  private cancelDockIconDrag(): void {
    this.draggingDockAppId = '';
    this.dockDragOffsetX = 0;
    this.dockDragOffsetY = 0;
    this.dockDragTargetCellX = -1;
    this.dockDragTargetCellY = -1;
  }

  private startDesktopIconDrag(item: DesktopAppGridItem): void {
    const normalized = this.normalizeDesktopItem(item);
    this.closeFloatingDesktopPanels();
    this.desktopEditMode = true;
    this.selectedDesktopAppId = normalized.id;
    this.draggingDesktopAppId = normalized.id;
    this.desktopDragOffsetX = 0;
    this.desktopDragOffsetY = 0;
    this.desktopDragTargetPage = normalized.page;
    this.desktopDragTargetCellX = normalized.cellX;
    this.desktopDragTargetCellY = normalized.cellY;
    this.desktopDragArmedAppId = '';
    this.desktopDragOverDock = false;
    this.showDesktopStatus('拖动图标调整位置');
  }

  private updateDesktopIconDrag(item: DesktopAppGridItem, event: GestureEvent): void {
    if (this.draggingDesktopAppId !== item.id) {
      return;
    }
    this.updateDesktopIconDragFromOffset(item, event.offsetX, event.offsetY);
  }

  private updateDesktopIconDragFromOffset(
    item: DesktopAppGridItem,
    offsetX: number,
    offsetY: number,
    point?: TouchObject
  ): void {
    if (this.draggingDesktopAppId !== item.id) {
      return;
    }
    this.desktopDragOffsetX = offsetX;
    this.desktopDragOffsetY = offsetY;
    this.desktopDragOverDock = point !== undefined && this.isDesktopDragPointOverDock(point);
    const target = this.desktopCellFromDragOffset(item, offsetX, offsetY);
    this.desktopDragTargetPage = target.page;
    this.desktopDragTargetCellX = target.cellX;
    this.desktopDragTargetCellY = target.cellY;
  }

  private finishDesktopIconDrag(item: DesktopAppGridItem, event: GestureEvent): void {
    if (this.draggingDesktopAppId !== item.id) {
      return;
    }
    this.finishDesktopIconDragFromOffset(item, event.offsetX, event.offsetY);
  }

  private finishDesktopIconDragFromOffset(
    item: DesktopAppGridItem,
    offsetX: number,
    offsetY: number,
    point?: TouchObject
  ): void {
    if (this.draggingDesktopAppId !== item.id) {
      return;
    }
    if (point !== undefined && this.isDesktopDragPointOverDock(point)) {
      const insertIndex = this.findDesktopDockInsertIndex(point.windowX);
      this.addDesktopAppKeyToDock(item.appKey, insertIndex);
      this.cancelDesktopIconDrag();
      return;
    }
    const target = this.desktopCellFromDragOffset(item, offsetX, offsetY);
    const originalPage = item.page;
    const moved = this.moveDesktopAppToCell(item.id, target.page, target.cellX, target.cellY);
    this.cancelDesktopIconDrag();
    if (moved) {
      const name = this.appForKey(item.appKey)?.name ?? item.appKey;
      this.showDesktopStatus(target.page !== originalPage ? `${name} 已移动到第 ${target.page + 1} 页` : `${name} 已移动`);
    }
  }

  private cancelDesktopIconDrag(): void {
    this.draggingDesktopAppId = '';
    this.desktopDragOffsetX = 0;
    this.desktopDragOffsetY = 0;
    this.desktopDragTargetCellX = -1;
    this.desktopDragTargetCellY = -1;
    this.desktopDragOverDock = false;
  }

  private startRightWidgetDrag(item: DesktopWidgetModel): void {
    const normalized = this.normalizeWidget(item);
    if (this.isRightWidgetLocked(normalized)) {
      return;
    }
    this.closeFloatingDesktopPanels();
    this.rightWidgetEditMode = true;
    this.selectedRightWidgetId = normalized.id;
    this.draggingRightWidgetId = normalized.id;
    this.rightWidgetDragOffsetX = 0;
    this.rightWidgetDragOffsetY = 0;
    this.rightWidgetDragTargetPage = normalized.page;
    this.rightWidgetDragTargetCellX = normalized.cellX;
    this.rightWidgetDragTargetCellY = normalized.cellY;
    this.hideRightWidgetEditorPanelTemporarily();
    this.showDesktopStatus('拖动小组件调整位置');
  }

  private updateRightWidgetDrag(item: DesktopWidgetModel, offsetX: number, offsetY: number): void {
    if (this.draggingRightWidgetId !== item.id) {
      return;
    }
    this.rightWidgetDragOffsetX = offsetX;
    this.rightWidgetDragOffsetY = offsetY;
    const target = this.rightWidgetCellFromDragOffset(item, offsetX, offsetY);
    this.rightWidgetDragTargetPage = target.page;
    this.rightWidgetDragTargetCellX = target.cellX;
    this.rightWidgetDragTargetCellY = target.cellY;
  }

  private finishRightWidgetDrag(item: DesktopWidgetModel, offsetX: number, offsetY: number): void {
    if (this.draggingRightWidgetId !== item.id) {
      return;
    }
    const target = this.rightWidgetCellFromDragOffset(item, offsetX, offsetY);
    const moved = this.moveRightWidgetToCell(item.id, target.page, target.cellX, target.cellY);
    this.cancelRightWidgetDrag();
    this.showRightWidgetEditorPanel();
    if (moved) {
      this.showDesktopStatus(target.page !== item.page ? `${item.title} 已移动到第 ${target.page + 1} 页` : `${item.title} 已移动`);
    }
  }

  private cancelRightWidgetDrag(): void {
    const hadDrag = this.draggingRightWidgetId.length > 0;
    this.draggingRightWidgetId = '';
    this.rightWidgetDragOffsetX = 0;
    this.rightWidgetDragOffsetY = 0;
    this.rightWidgetDragTargetPage = 0;
    this.rightWidgetDragTargetCellX = -1;
    this.rightWidgetDragTargetCellY = -1;
    if (hadDrag) {
      this.showRightWidgetEditorPanel();
    }
  }

  private numericDockSurfaceWidthVp(): number {
    const width = this.dockSurfaceWidth();
    if (typeof width === 'number') {
      return width;
    }
    return this.viewportWidthOrFallbackVp() * 0.94;
  }

  private isDesktopDragPointOverDock(point: TouchObject): boolean {
    if (!this.desktopDockEnabled || !this.dockVisible) {
      return false;
    }
    const viewportWidth = this.viewportWidthOrFallbackVp();
    const viewportHeight = this.viewportHeightVp > 0 ? this.viewportHeightVp : 800;
    const dockWidth = this.numericDockSurfaceWidthVp();
    const dockHeight = this.dockSurfaceHeightVp();
    const dockBottom = this.dockSurfaceBottomMarginVp();
    const left = Math.max(0, (viewportWidth - dockWidth) / 2) - DESKTOP_DOCK_DROP_HIT_SLOP_VP;
    const right = Math.min(viewportWidth, left + dockWidth + DESKTOP_DOCK_DROP_HIT_SLOP_VP * 2);
    const top = viewportHeight - dockBottom - dockHeight - DESKTOP_DOCK_DROP_HIT_SLOP_VP;
    const bottom = viewportHeight - dockBottom + DESKTOP_DOCK_DROP_HIT_SLOP_VP;
    return point.windowX >= left && point.windowX <= right && point.windowY >= top && point.windowY <= bottom;
  }

  private findDesktopDockInsertIndex(windowX: number): number {
    const dockLeft = Math.max(0, (this.viewportWidthOrFallbackVp() - this.numericDockSurfaceWidthVp()) / 2);
    const localX = windowX - dockLeft;
    const itemSize = this.dockAppItemSizeVp();
    const itemGap = 8;
    let cursor = this.dockHorizontalPaddingVp();
    if (this.enableNavApps) {
      cursor += Math.max(46, Math.min(60, itemSize)) + itemGap;
    }
    if (this.enableNavBack) {
      cursor += Math.max(46, Math.min(54, itemSize)) + itemGap;
    }
    const visibleApps = this.visibleDockApps();
    for (let index = 0; index < visibleApps.length; index += 1) {
      if (localX < cursor + itemSize / 2) {
        return index;
      }
      cursor += itemSize + itemGap;
    }
    return visibleApps.length;
  }

  private dockAppAnchor(appId: string): FloatingPoint {
    const dockLeft = Math.max(0, (this.viewportWidthOrFallbackVp() - this.numericDockSurfaceWidthVp()) / 2);
    const itemSize = this.dockAppItemSizeVp();
    const itemGap = 8;
    let cursor = this.dockHorizontalPaddingVp();
    if (this.enableNavApps) {
      cursor += Math.max(46, Math.min(60, itemSize)) + itemGap;
    }
    if (this.enableNavBack) {
      cursor += Math.max(46, Math.min(54, itemSize)) + itemGap;
    }
    const appIndex = Math.max(0, this.visibleDockApps().findIndex((app: DockAppModel) => app.id === appId));
    const viewportHeight = this.viewportHeightVp > 0 ? this.viewportHeightVp : 800;
    return {
      x: Math.round(dockLeft + cursor + appIndex * (itemSize + itemGap) + itemSize / 2),
      y: Math.round(viewportHeight - this.dockSurfaceBottomMarginVp() - this.dockSurfaceHeightVp() + this.dockAppItemHeightVp() / 2)
    } as FloatingPoint;
  }

  private desktopGridWindowLeftVp(): number {
    if (this.desktopLayoutMode === SmartDockLayoutMode.Tablet) {
      return this.tabletWorkspaceStartMarginVp();
    }
    return 24;
  }

  private desktopGridWindowTopVp(): number {
    if (this.desktopLayoutMode === SmartDockLayoutMode.Tablet) {
      return this.tabletWorkspaceTopMarginVp();
    }
    return 104;
  }

  private isPointNearDesktopGrid(windowX: number, windowY: number): boolean {
    if (this.desktopGridWidthVp <= 0 || this.desktopGridHeightVp <= 0) {
      return true;
    }
    const left = this.desktopGridWindowLeftVp() - DESKTOP_DOCK_DROP_HIT_SLOP_VP;
    const top = this.desktopGridWindowTopVp() - DESKTOP_DOCK_DROP_HIT_SLOP_VP;
    const right = this.desktopGridWindowLeftVp() + this.desktopGridWidthVp + DESKTOP_DOCK_DROP_HIT_SLOP_VP;
    const bottom = this.desktopGridWindowTopVp() + this.desktopGridHeightVp + DESKTOP_DOCK_DROP_HIT_SLOP_VP;
    return windowX >= left && windowX <= right && windowY >= top && windowY <= bottom;
  }

  private desktopCellFromWindowPoint(windowX: number, windowY: number): DesktopCellPosition {
    const columns = this.effectiveDesktopColumns();
    const rows = this.effectiveDesktopRows();
    const padding = this.desktopGridPadding();
    const pitchX = this.desktopDragCellWidth() + this.desktopGridGap();
    const pitchY = this.desktopDragCellHeight() + this.desktopGridGap();
    const localX = windowX - this.desktopGridWindowLeftVp() - padding;
    const localY = windowY - this.desktopGridWindowTopVp() - padding;
    const targetX = Math.round((localX - this.desktopDragCellWidth() / 2) / Math.max(1, pitchX));
    const targetY = Math.round((localY - this.desktopDragCellHeight() / 2) / Math.max(1, pitchY));
    return {
      page: this.currentPage,
      cellX: Math.max(0, Math.min(columns - 1, targetX)),
      cellY: Math.max(0, Math.min(rows - 1, targetY))
    } as DesktopCellPosition;
  }

  private desktopCellFromDragOffset(
    item: DesktopAppGridItem,
    offsetX: number,
    offsetY: number
  ): DesktopCellPosition {
    const normalized = this.normalizeDesktopItem(item);
    const columns = this.effectiveDesktopColumns();
    const rows = this.effectiveDesktopRows();
    const pitchX = this.desktopDragCellWidth() + this.desktopGridGap();
    const pitchY = this.desktopDragCellHeight() + this.desktopGridGap();
    let targetPage = normalized.page;
    let targetX = normalized.cellX + Math.round(offsetX / Math.max(1, pitchX));
    const visualCenterX = this.desktopItemX(normalized) + this.desktopItemWidth(normalized) / 2 + offsetX;
    const targetY = Math.max(0, Math.min(rows - normalized.spanY,
      normalized.cellY + Math.round(offsetY / Math.max(1, pitchY))));
    const canCrossPage = Math.abs(offsetX) >= DESKTOP_DRAG_EDGE_TRAVEL_VP &&
      Math.abs(offsetX) > Math.abs(offsetY) * 1.1;

    if (canCrossPage) {
      if (targetX < 0 && targetPage > 0) {
        targetPage -= 1;
        targetX = columns - normalized.spanX;
      } else if (targetX > columns - normalized.spanX) {
        targetPage += 1;
        targetX = 0;
      } else if (offsetX < 0 && visualCenterX <= DESKTOP_DRAG_EDGE_HOT_ZONE_VP && targetPage > 0) {
        targetPage -= 1;
        targetX = columns - normalized.spanX;
      } else if (offsetX > 0 && visualCenterX >= this.desktopGridWidthVp - DESKTOP_DRAG_EDGE_HOT_ZONE_VP) {
        targetPage += 1;
        targetX = 0;
      }
    }

    return {
      page: Math.max(0, Math.min(targetPage, DESKTOP_MAX_PAGES - 1)),
      cellX: Math.max(0, Math.min(columns - normalized.spanX, targetX)),
      cellY: targetY
    } as DesktopCellPosition;
  }

  private rightWidgetCellFromDragOffset(
    item: DesktopWidgetModel,
    offsetX: number,
    offsetY: number
  ): DesktopCellPosition {
    const normalized = this.normalizeWidget(item);
    const columns = this.effectiveDesktopColumns();
    const rows = this.effectiveDesktopRows();
    const pitchX = this.desktopDragCellWidth() + this.desktopGridGap();
    const pitchY = this.desktopDragCellHeight() + this.desktopGridGap();
    let targetPage = normalized.page;
    let targetX = normalized.cellX + Math.round(offsetX / Math.max(1, pitchX));
    const targetY = Math.max(0, Math.min(rows - normalized.spanY,
      normalized.cellY + Math.round(offsetY / Math.max(1, pitchY))));
    const visualCenterX = this.desktopWidgetX(normalized) + this.desktopWidgetWidth(normalized) / 2 + offsetX;
    const canCrossPage = Math.abs(offsetX) >= DESKTOP_DRAG_EDGE_TRAVEL_VP &&
      Math.abs(offsetX) > Math.abs(offsetY) * 1.1;

    if (canCrossPage) {
      if (targetX < 0 && targetPage > 0) {
        targetPage -= 1;
        targetX = columns - normalized.spanX;
      } else if (targetX > columns - normalized.spanX) {
        targetPage += 1;
        targetX = 0;
      } else if (offsetX < 0 && visualCenterX <= DESKTOP_DRAG_EDGE_HOT_ZONE_VP && targetPage > 0) {
        targetPage -= 1;
        targetX = columns - normalized.spanX;
      } else if (offsetX > 0 && visualCenterX >= this.desktopGridWidthVp - DESKTOP_DRAG_EDGE_HOT_ZONE_VP) {
        targetPage += 1;
        targetX = 0;
      }
    }

    return {
      page: Math.max(0, Math.min(targetPage, DESKTOP_MAX_PAGES - 1)),
      cellX: Math.max(0, Math.min(columns - normalized.spanX, targetX)),
      cellY: targetY
    } as DesktopCellPosition;
  }

  private moveDesktopAppToCell(itemId: string, page: number, cellX: number, cellY: number): boolean {
    const selected = this.desktopApps.find((item: DesktopAppGridItem) => item.id === itemId);
    if (selected === undefined) {
      return false;
    }
    const normalized = this.normalizeDesktopItem(selected);
    const targetPage = Math.max(0, Math.min(page, DESKTOP_MAX_PAGES - 1));
    const columns = this.effectiveDesktopColumns();
    const rows = this.effectiveDesktopRows();
    const targetX = Math.max(0, Math.min(columns - normalized.spanX, cellX));
    const targetY = Math.max(0, Math.min(rows - normalized.spanY, cellY));
    if (normalized.page === targetPage && normalized.cellX === targetX && normalized.cellY === targetY) {
      return false;
    }
    if (this.desktopCellOccupied(targetPage, targetX, targetY, selected.id)) {
      const swapped = this.swapDesktopApps(selected.id, targetPage, targetX, targetY);
      if (swapped) {
        const previousPage = this.currentPage;
        if (targetPage !== previousPage) {
          this.startDesktopPageTransition(previousPage, targetPage);
        }
        this.currentPage = targetPage;
        this.selectedDesktopAppId = selected.id;
        this.persistCurrentLayout();
      }
      return swapped;
    }
    this.desktopApps = this.desktopApps.map((item: DesktopAppGridItem): DesktopAppGridItem => {
      if (item.id !== selected.id) {
        return item;
      }
      return {
        id: normalized.id,
        appKey: normalized.appKey,
        page: targetPage,
        cellX: targetX,
        cellY: targetY,
        spanX: normalized.spanX,
        spanY: normalized.spanY
      };
    });
    const previousPage = this.currentPage;
    if (targetPage !== previousPage) {
      this.startDesktopPageTransition(previousPage, targetPage);
    }
    this.currentPage = targetPage;
    this.selectedDesktopAppId = selected.id;
    this.persistCurrentLayout();
    return true;
  }

  private moveRightWidgetToCell(itemId: string, page: number, cellX: number, cellY: number): boolean {
    const selected = this.widgets.find((item: DesktopWidgetModel) => item.id === itemId);
    if (selected === undefined) {
      return false;
    }
    const normalized = this.normalizeWidget(selected);
    if (this.isRightWidgetLocked(normalized)) {
      return false;
    }
    const targetPage = Math.max(0, Math.min(page, DESKTOP_MAX_PAGES - 1));
    const columns = this.effectiveDesktopColumns();
    const rows = this.effectiveDesktopRows();
    const targetX = Math.max(0, Math.min(columns - normalized.spanX, cellX));
    const targetY = Math.max(0, Math.min(rows - normalized.spanY, cellY));
    if (normalized.page === targetPage && normalized.cellX === targetX && normalized.cellY === targetY) {
      return false;
    }
    if (this.desktopRectOccupied(targetPage, targetX, targetY, normalized.spanX, normalized.spanY, selected.id)) {
      const fallback = this.findAvailableDesktopCell(targetPage, selected.id, normalized.spanX, normalized.spanY);
      if (fallback === undefined) {
        this.showDesktopStatus('当前位置放不下这个小组件');
        return false;
      }
      return this.moveRightWidgetToCell(itemId, fallback.page, fallback.cellX, fallback.cellY);
    }
    const previousPage = this.currentPage;
    if (targetPage !== previousPage) {
      this.startDesktopPageTransition(previousPage, targetPage);
    }
    this.updateRightWidgetItem(this.copyRightWidget(normalized, targetPage, targetX, targetY, normalized.spanX,
      normalized.spanY, this.widgetOpacity(normalized), this.widgetCornerRadius(normalized),
      this.isRightWidgetLocked(normalized)));
    this.currentPage = targetPage;
    return true;
  }

  private moveSelectedDesktopApp(dx: number, dy: number): void {
    const selected = this.selectedDesktopApp();
    if (selected === undefined) {
      return;
    }
    const normalized = this.normalizeDesktopItem(selected);
    const columns = this.effectiveDesktopColumns();
    const rows = this.effectiveDesktopRows();
    const targetX = Math.max(0, Math.min(columns - normalized.spanX, normalized.cellX + dx));
    const targetY = Math.max(0, Math.min(rows - normalized.spanY, normalized.cellY + dy));
    if (targetX === normalized.cellX && targetY === normalized.cellY) {
      return;
    }
    if (this.desktopCellOccupied(normalized.page, targetX, targetY, selected.id)) {
      const swapped = this.swapDesktopApps(selected.id, normalized.page, targetX, targetY);
      if (swapped) {
        this.persistCurrentLayout();
      }
      return;
    }
    this.updateDesktopAppItem({
      id: normalized.id,
      appKey: normalized.appKey,
      page: normalized.page,
      cellX: targetX,
      cellY: targetY,
      spanX: normalized.spanX,
      spanY: normalized.spanY
    });
  }

  private moveSelectedDesktopAppToPage(delta: number): void {
    const selected = this.selectedDesktopApp();
    if (selected === undefined) {
      return;
    }
    const targetPage = Math.max(0, Math.min(selected.page + delta, DESKTOP_MAX_PAGES - 1));
    const cell = this.findAvailableDesktopCell(targetPage, selected.id);
    if (cell === undefined) {
      return;
    }
    const normalized = this.normalizeDesktopItem(selected);
    const previousPage = this.currentPage;
    if (cell.page !== previousPage) {
      this.startDesktopPageTransition(previousPage, cell.page);
    }
    this.updateDesktopAppItem({
      id: normalized.id,
      appKey: normalized.appKey,
      page: cell.page,
      cellX: cell.cellX,
      cellY: cell.cellY,
      spanX: normalized.spanX,
      spanY: normalized.spanY
    });
    this.currentPage = cell.page;
  }

  private compactDesktopLayout(): void {
    this.compactDesktopAppsForGrid();
    this.persistCurrentLayout();
    this.showDesktopStatus('桌面图标已整理');
  }

  private compactDesktopAppsForGrid(): void {
    const occupied = new Set<string>();
    this.widgets = this.widgets.map((item: DesktopWidgetModel): DesktopWidgetModel => {
      return this.normalizeWidget(item);
    });
    this.widgets.forEach((item: DesktopWidgetModel) => {
      this.occupyDesktopCells(occupied, item.page, item.cellX, item.cellY, item.spanX, item.spanY);
    });
    const sorted = this.desktopApps.slice().sort((a: DesktopAppGridItem, b: DesktopAppGridItem) => {
      const pageDelta = a.page - b.page;
      if (pageDelta !== 0) {
        return pageDelta;
      }
      const rowDelta = a.cellY - b.cellY;
      return rowDelta !== 0 ? rowDelta : a.cellX - b.cellX;
    });
    const result: DesktopAppGridItem[] = [];
    sorted.forEach((item: DesktopAppGridItem) => {
      const target = this.findAvailableCellForReflow(occupied, item.page);
      if (target === undefined) {
        return;
      }
      this.occupyDesktopCells(occupied, target.page, target.cellX, target.cellY, 1, 1);
      result.push({
        id: item.id,
        appKey: item.appKey,
        page: target.page,
        cellX: target.cellX,
        cellY: target.cellY,
        spanX: 1,
        spanY: 1
      });
    });
    this.desktopApps = result;
    this.currentPage = Math.min(this.currentPage, this.desktopPageCount() - 1);
  }

  private toggleDesktopLayoutMode(): void {
    const nextMode = this.desktopLayoutMode === SmartDockLayoutMode.Tablet
      ? SmartDockLayoutMode.Desktop
      : SmartDockLayoutMode.Tablet;
    this.desktopLayoutMode = nextMode;
    this.reflowDesktopAppsForGrid();
    this.persistDesktopLayoutMode(nextMode);
    this.persistCurrentLayout();
    this.showDesktopStatus(nextMode === SmartDockLayoutMode.Tablet ? '已切换到平板布局' : '已切换到桌面布局');
  }

  private runDesktopDoubleTapAction(): void {
    if (this.doubleTapAction === 'toggle_layout_mode') {
      this.toggleDesktopLayoutMode();
      return;
    }
    if (this.doubleTapAction === 'voice_assistant') {
      this.showDesktopStatus('语音智能体暂不迁移');
      return;
    }
    const firstApp = this.currentPageApps()[0] ?? this.desktopApps[0];
    if (firstApp !== undefined) {
      this.launchAppKey(firstApp.appKey);
      return;
    }
    this.openAppDrawer();
  }

  private handleDesktopPinchEditGesture(scale: number): void {
    if (this.desktopEditMode ||
      this.rightWidgetEditMode ||
      this.draggingDesktopAppId.length > 0 ||
      this.draggingDockAppId.length > 0 ||
      this.draggingRightWidgetId.length > 0 ||
      this.desktopMenuVisible ||
      this.desktopAppMenuVisible ||
      this.dockAppMenuVisible) {
      return;
    }
    if (scale > 0 && scale <= 0.84) {
      this.toggleDesktopEditMode();
    }
  }

  private persistDesktopLayoutMode(mode: SmartDockLayoutMode): void {
    const context = this.hostContext();
    if (context === undefined) {
      return;
    }
    this.settingsStore.load(context).then((settings: SmartDockSettings) => {
      settings.desktopLayoutMode = mode;
      this.settingsStore.save(context, settings).catch(() => {
      });
    }).catch(() => {
    });
  }

  private applyWallpaperUriForCurrentMode(uri: string): void {
    if (this.desktopLayoutMode === SmartDockLayoutMode.Tablet) {
      this.tabletDesktopWallpaperUri = uri;
      return;
    }
    this.desktopWallpaperUri = uri;
  }

  private persistDesktopWallpaper(): void {
    const context = this.hostContext();
    if (context === undefined) {
      return;
    }
    this.settingsStore.load(context).then((settings: SmartDockSettings) => {
      settings.desktopWallpaperUri = this.desktopWallpaperUri;
      settings.tabletDesktopWallpaperUri = this.tabletDesktopWallpaperUri;
      this.settingsStore.save(context, settings).catch(() => {
      });
    }).catch(() => {
    });
  }

  private persistDesktopVisualSettings(): void {
    const context = this.hostContext();
    if (context === undefined) {
      return;
    }
    this.settingsStore.load(context).then((settings: SmartDockSettings) => {
      settings.desktopColumns = this.desktopColumns;
      settings.desktopRows = this.desktopRows;
      settings.tabletDesktopColumns = this.tabletDesktopColumns;
      settings.tabletDesktopRows = this.tabletDesktopRows;
      settings.desktopIconSizeVp = this.desktopIconSizeVp;
      settings.desktopLabelSizeSp = this.desktopLabelSizeSp;
      this.settingsStore.save(context, settings).catch(() => {
      });
    }).catch(() => {
    });
  }

  private updateDesktopAppItem(nextItem: DesktopAppGridItem): void {
    this.desktopApps = this.desktopApps.map((item: DesktopAppGridItem): DesktopAppGridItem => {
      return item.id === nextItem.id ? nextItem : item;
    });
    this.selectedDesktopAppId = nextItem.id;
    this.persistCurrentLayout();
  }

  private swapDesktopApps(itemId: string, page: number, cellX: number, cellY: number): boolean {
    const selected = this.desktopApps.find((item: DesktopAppGridItem) => item.id === itemId);
    const target = this.desktopApps.find((item: DesktopAppGridItem) => {
      return item.id !== itemId && item.page === page && item.cellX === cellX && item.cellY === cellY;
    });
    if (selected === undefined || target === undefined) {
      return false;
    }
    const normalizedSelected = this.normalizeDesktopItem(selected);
    const normalizedTarget = this.normalizeDesktopItem(target);
    const nextSelected: DesktopAppGridItem = {
      id: normalizedSelected.id,
      appKey: normalizedSelected.appKey,
      page,
      cellX,
      cellY,
      spanX: normalizedSelected.spanX,
      spanY: normalizedSelected.spanY
    };
    const nextTarget: DesktopAppGridItem = {
      id: normalizedTarget.id,
      appKey: normalizedTarget.appKey,
      page: normalizedSelected.page,
      cellX: normalizedSelected.cellX,
      cellY: normalizedSelected.cellY,
      spanX: normalizedTarget.spanX,
      spanY: normalizedTarget.spanY
    };
    this.desktopApps = this.desktopApps.map((item: DesktopAppGridItem): DesktopAppGridItem => {
      if (item.id === itemId) {
        return nextSelected;
      }
      if (item.id === target.id) {
        return nextTarget;
      }
      return item;
    });
    return true;
  }

  private findAvailableDesktopCell(
    page: number,
    ignoreId: string = '',
    spanX: number = 1,
    spanY: number = 1
  ): DesktopCellPosition | undefined {
    const safePage = Math.max(0, Math.min(page, DESKTOP_MAX_PAGES - 1));
    const columns = this.effectiveDesktopColumns();
    const rows = this.effectiveDesktopRows();
    const safeSpanX = Math.max(1, Math.min(spanX, columns));
    const safeSpanY = Math.max(1, Math.min(spanY, rows));
    for (let y = 0; y <= rows - safeSpanY; y += 1) {
      for (let x = 0; x <= columns - safeSpanX; x += 1) {
        if (!this.desktopRectOccupied(safePage, x, y, safeSpanX, safeSpanY, ignoreId)) {
          return { page: safePage, cellX: x, cellY: y } as DesktopCellPosition;
        }
      }
    }
    return undefined;
  }

  private desktopCellOccupied(page: number, cellX: number, cellY: number, ignoreId: string = ''): boolean {
    return this.desktopRectOccupied(page, cellX, cellY, 1, 1, ignoreId);
  }

  private desktopRectOccupied(
    page: number,
    cellX: number,
    cellY: number,
    spanX: number,
    spanY: number,
    ignoreId: string = ''
  ): boolean {
    const right = cellX + Math.max(1, spanX);
    const bottom = cellY + Math.max(1, spanY);
    const appOccupied = this.desktopApps.some((item: DesktopAppGridItem) => {
      if (item.id === ignoreId || item.page !== page) {
        return false;
      }
      const normalized = this.normalizeDesktopItem(item);
      return this.desktopRectsOverlap(cellX, cellY, right, bottom,
        normalized.cellX, normalized.cellY, normalized.cellX + normalized.spanX, normalized.cellY + normalized.spanY);
    });
    if (appOccupied) {
      return true;
    }
    return this.widgets.some((item: DesktopWidgetModel) => {
      if (item.id === ignoreId || item.page !== page) {
        return false;
      }
      const normalized = this.normalizeWidget(item);
      return this.desktopRectsOverlap(cellX, cellY, right, bottom,
        normalized.cellX, normalized.cellY, normalized.cellX + normalized.spanX, normalized.cellY + normalized.spanY);
    });
  }

  private desktopRectsOverlap(
    leftA: number,
    topA: number,
    rightA: number,
    bottomA: number,
    leftB: number,
    topB: number,
    rightB: number,
    bottomB: number
  ): boolean {
    return leftA < rightB && rightA > leftB && topA < bottomB && bottomA > topB;
  }

  private normalizeDesktopItem(item: DesktopAppGridItem): DesktopAppGridItem {
    const safeColumns = this.effectiveDesktopColumns();
    const safeRows = this.effectiveDesktopRows();
    const spanX = Math.max(1, Math.min(item.spanX, safeColumns));
    const spanY = Math.max(1, Math.min(item.spanY, safeRows));
    return {
      id: item.id,
      appKey: item.appKey,
      page: Math.max(0, item.page),
      cellX: Math.max(0, Math.min(item.cellX, safeColumns - spanX)),
      cellY: Math.max(0, Math.min(item.cellY, safeRows - spanY)),
      spanX,
      spanY
    };
  }

  private normalizeWidget(item: DesktopWidgetModel): DesktopWidgetModel {
    const safeColumns = this.effectiveDesktopColumns();
    const safeRows = this.effectiveDesktopRows();
    const spanX = Math.max(1, Math.min(item.spanX, safeColumns));
    const spanY = Math.max(1, Math.min(item.spanY, safeRows));
    const defaultSpanX = Math.max(1, Math.min(item.defaultSpanX ?? spanX, safeColumns));
    const defaultSpanY = Math.max(1, Math.min(item.defaultSpanY ?? spanY, safeRows));
    return {
      id: item.id,
      provider: item.provider,
      title: item.title,
      subtitle: item.subtitle,
      page: Math.max(0, item.page),
      cellX: Math.max(0, Math.min(item.cellX, safeColumns - spanX)),
      cellY: Math.max(0, Math.min(item.cellY, safeRows - spanY)),
      spanX,
      spanY,
      defaultSpanX,
      defaultSpanY,
      opacity: this.widgetOpacity(item),
      cornerRadiusVp: this.widgetCornerRadius(item),
      locked: this.isRightWidgetLocked(item),
      accent: this.widgetAccent(item)
    };
  }

  private migrateDefaultRightWidgetPlacement(): void {
    if (this.desktopLayoutMode !== SmartDockLayoutMode.Tablet) {
      return;
    }
    const columns = this.effectiveDesktopColumns();
    const rows = this.effectiveDesktopRows();
    if (columns < 6) {
      return;
    }
    const rightColumn = Math.max(0, columns - 3);
    this.widgets = this.widgets.map((item: DesktopWidgetModel): DesktopWidgetModel => {
      const normalized = this.normalizeWidget(item);
      const key = normalized.provider ?? normalized.id;
      if (key.indexOf('weather') >= 0) {
        return this.copyRightWidget(normalized, normalized.page, rightColumn, 0, 3, Math.min(2, rows),
          this.widgetOpacity(normalized), this.widgetCornerRadius(normalized), this.isRightWidgetLocked(normalized));
      }
      if (key.indexOf('today') >= 0 || key.indexOf('tasks') >= 0) {
        const spanY = Math.min(2, rows);
        return this.copyRightWidget(normalized, normalized.page, rightColumn, Math.max(0, Math.min(2, rows - spanY)),
          3, spanY, this.widgetOpacity(normalized), this.widgetCornerRadius(normalized),
          this.isRightWidgetLocked(normalized));
      }
      return normalized;
    });
  }

  private reflowDesktopAppsForGrid(): void {
    const normalizedWidgets = this.widgets.map((item: DesktopWidgetModel): DesktopWidgetModel => {
      return this.normalizeWidget(item);
    });
    this.widgets = normalizedWidgets;
    const normalized = this.desktopApps.map((item: DesktopAppGridItem): DesktopAppGridItem => {
      return this.normalizeDesktopItem(item);
    });
    const seen = new Set<string>();
    const occupied = new Set<string>();
    normalizedWidgets.forEach((item: DesktopWidgetModel) => {
      this.occupyDesktopCells(occupied, item.page, item.cellX, item.cellY, item.spanX, item.spanY);
    });
    const result: DesktopAppGridItem[] = [];
    normalized.forEach((item: DesktopAppGridItem) => {
      if (seen.has(item.appKey)) {
        return;
      }
      seen.add(item.appKey);
      const key = `${item.page}:${item.cellX}:${item.cellY}`;
      if (!occupied.has(key)) {
        this.occupyDesktopCells(occupied, item.page, item.cellX, item.cellY, item.spanX, item.spanY);
        result.push(item);
        return;
      }
      const fallback = this.findAvailableCellForReflow(occupied, item.page);
      if (fallback !== undefined) {
        this.occupyDesktopCells(occupied, fallback.page, fallback.cellX, fallback.cellY, item.spanX, item.spanY);
        result.push({
          id: item.id,
          appKey: item.appKey,
          page: fallback.page,
          cellX: fallback.cellX,
          cellY: fallback.cellY,
          spanX: item.spanX,
          spanY: item.spanY
        });
      }
    });
    this.desktopApps = result;
    this.currentPage = Math.min(this.currentPage, this.desktopPageCount() - 1);
    this.syncDesktopPageState();
  }

  private occupyDesktopCells(
    occupied: Set<string>,
    page: number,
    cellX: number,
    cellY: number,
    spanX: number,
    spanY: number
  ): void {
    for (let y = cellY; y < cellY + Math.max(1, spanY); y += 1) {
      for (let x = cellX; x < cellX + Math.max(1, spanX); x += 1) {
        occupied.add(`${page}:${x}:${y}`);
      }
    }
  }

  private findAvailableCellForReflow(
    occupied: Set<string>,
    startPage: number
  ): DesktopCellPosition | undefined {
    const columns = this.effectiveDesktopColumns();
    const rows = this.effectiveDesktopRows();
    const lastPage = Math.min(DESKTOP_MAX_PAGES - 1, Math.max(this.maxDesktopPage() + 1, this.desktopPageCount() - 1));
    for (let page = Math.max(0, Math.min(startPage, DESKTOP_MAX_PAGES - 1)); page <= lastPage; page += 1) {
      for (let y = 0; y < rows; y += 1) {
        for (let x = 0; x < columns; x += 1) {
          if (!occupied.has(`${page}:${x}:${y}`)) {
            return { page, cellX: x, cellY: y } as DesktopCellPosition;
          }
        }
      }
    }
    return undefined;
  }

  private showDesktopStatus(text: string): void {
    this.desktopStatusText = text;
    setTimeout(() => {
      if (this.desktopStatusText === text) {
        this.desktopStatusText = '';
      }
    }, 2200);
  }

  private loadSettings(): void {
    const context = this.hostContext();
    if (context === undefined) {
      return;
    }

    this.settingsStore.load(context).then((settings: SmartDockSettings) => {
      this.desktopLayoutMode = settings.desktopLayoutMode;
      this.desktopDockEnabled = settings.desktopDockEnabled;
      this.displayThemeMode = settings.displayThemeMode;
      this.displayAccentColor = settings.displayAccentColor;
      this.desktopWallpaperUri = settings.desktopWallpaperUri;
      this.tabletDesktopWallpaperUri = settings.tabletDesktopWallpaperUri;
      this.desktopColumns = settings.desktopColumns;
      this.desktopRows = settings.desktopRows;
      this.tabletDesktopColumns = settings.tabletDesktopColumns;
      this.tabletDesktopRows = settings.tabletDesktopRows;
      this.desktopIconSizeVp = settings.desktopIconSizeVp;
      this.desktopLabelSizeSp = settings.desktopLabelSizeSp;
      this.singleLineLabels = settings.singleLineLabels;
      this.lockLandscape = settings.lockLandscape;
      this.applyOrientationLock(false);
      this.dockActivationMethod = settings.dockActivationMethod;
      this.dockActivationAreaVp = settings.dockActivationAreaVp;
      this.handleOpacity = settings.handleOpacity;
      this.handlePosition = settings.handlePosition;
      this.dockHeightVp = settings.dockHeightVp;
      this.maxRunningAppsPortrait = settings.maxRunningAppsPortrait;
      this.appMenuFullscreen = settings.appMenuFullscreen;
      this.appMenuWidthVp = settings.appMenuWidthVp;
      this.appMenuHeightVp = settings.appMenuHeightVp;
      this.appMenuColumns = settings.appMenuColumns;
      this.centerAppMenu = settings.centerAppMenu;
      this.enableAppHidingGrid = settings.enableAppHidingGrid;
      this.hiddenAppsGrid = settings.hiddenAppsGrid;
      this.userName = settings.userName;
      this.enableNavApps = settings.enableNavApps;
      this.enableNavBack = settings.enableNavBack;
      this.enableNavHome = settings.enableNavHome;
      this.enableNavRecents = settings.enableNavRecents;
      this.enableNavAssist = settings.enableNavAssist;
      this.enableQuickNotifications = settings.enableQuickNotifications;
      this.enableQuickBluetooth = settings.enableQuickBluetooth;
      this.enableQuickBattery = settings.enableQuickBattery;
      this.showBatteryLevel = settings.showBatteryLevel;
      this.enableQuickWifi = settings.enableQuickWifi;
      this.enableQuickVolume = settings.enableQuickVolume;
      this.enableQuickDate = settings.enableQuickDate;
      this.enableQuickPin = settings.enableQuickPin;
      this.showNotifications = settings.showNotifications;
      this.enableNotificationPanel = settings.enableNotificationPanel;
      this.dockTimeFormat = settings.dockTimeFormat;
      this.launchMode = settings.launchMode;
      this.doubleTapAction = settings.doubleTapAction;
      this.reflowDesktopAppsForGrid();
      if (!settings.desktopDockEnabled) {
        this.appDrawerVisible = false;
        this.notificationPanelVisible = false;
      }
    }).catch(() => {
      this.desktopLayoutMode = DEFAULT_SMARTDOCK_SETTINGS.desktopLayoutMode;
      this.desktopDockEnabled = DEFAULT_SMARTDOCK_SETTINGS.desktopDockEnabled;
      this.displayThemeMode = DEFAULT_SMARTDOCK_SETTINGS.displayThemeMode;
      this.displayAccentColor = DEFAULT_SMARTDOCK_SETTINGS.displayAccentColor;
      this.desktopWallpaperUri = DEFAULT_SMARTDOCK_SETTINGS.desktopWallpaperUri;
      this.tabletDesktopWallpaperUri = DEFAULT_SMARTDOCK_SETTINGS.tabletDesktopWallpaperUri;
      this.desktopColumns = DEFAULT_SMARTDOCK_SETTINGS.desktopColumns;
      this.desktopRows = DEFAULT_SMARTDOCK_SETTINGS.desktopRows;
      this.tabletDesktopColumns = DEFAULT_SMARTDOCK_SETTINGS.tabletDesktopColumns;
      this.tabletDesktopRows = DEFAULT_SMARTDOCK_SETTINGS.tabletDesktopRows;
      this.desktopIconSizeVp = DEFAULT_SMARTDOCK_SETTINGS.desktopIconSizeVp;
      this.desktopLabelSizeSp = DEFAULT_SMARTDOCK_SETTINGS.desktopLabelSizeSp;
      this.singleLineLabels = DEFAULT_SMARTDOCK_SETTINGS.singleLineLabels;
      this.lockLandscape = DEFAULT_SMARTDOCK_SETTINGS.lockLandscape;
      this.dockActivationMethod = DEFAULT_SMARTDOCK_SETTINGS.dockActivationMethod;
      this.dockActivationAreaVp = DEFAULT_SMARTDOCK_SETTINGS.dockActivationAreaVp;
      this.handleOpacity = DEFAULT_SMARTDOCK_SETTINGS.handleOpacity;
      this.handlePosition = DEFAULT_SMARTDOCK_SETTINGS.handlePosition;
      this.dockHeightVp = DEFAULT_SMARTDOCK_SETTINGS.dockHeightVp;
      this.maxRunningAppsPortrait = DEFAULT_SMARTDOCK_SETTINGS.maxRunningAppsPortrait;
      this.appMenuFullscreen = DEFAULT_SMARTDOCK_SETTINGS.appMenuFullscreen;
      this.appMenuWidthVp = DEFAULT_SMARTDOCK_SETTINGS.appMenuWidthVp;
      this.appMenuHeightVp = DEFAULT_SMARTDOCK_SETTINGS.appMenuHeightVp;
      this.appMenuColumns = DEFAULT_SMARTDOCK_SETTINGS.appMenuColumns;
      this.centerAppMenu = DEFAULT_SMARTDOCK_SETTINGS.centerAppMenu;
      this.enableAppHidingGrid = DEFAULT_SMARTDOCK_SETTINGS.enableAppHidingGrid;
      this.hiddenAppsGrid = DEFAULT_SMARTDOCK_SETTINGS.hiddenAppsGrid;
      this.userName = DEFAULT_SMARTDOCK_SETTINGS.userName;
      this.enableNavApps = DEFAULT_SMARTDOCK_SETTINGS.enableNavApps;
      this.enableNavBack = DEFAULT_SMARTDOCK_SETTINGS.enableNavBack;
      this.enableNavHome = DEFAULT_SMARTDOCK_SETTINGS.enableNavHome;
      this.enableNavRecents = DEFAULT_SMARTDOCK_SETTINGS.enableNavRecents;
      this.enableNavAssist = DEFAULT_SMARTDOCK_SETTINGS.enableNavAssist;
      this.enableQuickNotifications = DEFAULT_SMARTDOCK_SETTINGS.enableQuickNotifications;
      this.enableQuickBluetooth = DEFAULT_SMARTDOCK_SETTINGS.enableQuickBluetooth;
      this.enableQuickBattery = DEFAULT_SMARTDOCK_SETTINGS.enableQuickBattery;
      this.showBatteryLevel = DEFAULT_SMARTDOCK_SETTINGS.showBatteryLevel;
      this.enableQuickWifi = DEFAULT_SMARTDOCK_SETTINGS.enableQuickWifi;
      this.enableQuickVolume = DEFAULT_SMARTDOCK_SETTINGS.enableQuickVolume;
      this.enableQuickDate = DEFAULT_SMARTDOCK_SETTINGS.enableQuickDate;
      this.enableQuickPin = DEFAULT_SMARTDOCK_SETTINGS.enableQuickPin;
      this.showNotifications = DEFAULT_SMARTDOCK_SETTINGS.showNotifications;
      this.enableNotificationPanel = DEFAULT_SMARTDOCK_SETTINGS.enableNotificationPanel;
      this.dockTimeFormat = DEFAULT_SMARTDOCK_SETTINGS.dockTimeFormat;
      this.launchMode = DEFAULT_SMARTDOCK_SETTINGS.launchMode;
      this.doubleTapAction = DEFAULT_SMARTDOCK_SETTINGS.doubleTapAction;
    });
  }

  private persistNotificationSwitch(): void {
    const context = this.hostContext();
    if (context === undefined) {
      return;
    }

    this.settingsStore.load(context).then((settings: SmartDockSettings) => {
      settings.showNotifications = this.showNotifications;
      this.settingsStore.save(context, settings).catch(() => {
      });
    }).catch(() => {
    });
  }

  private loadInitialLayout(): void {
    const context = this.hostContext();
    if (context === undefined) {
      this.loadAppCatalog(true);
      return;
    }

    this.layoutStore.loadOptional(context).then((snapshot: DesktopLayoutSnapshot | undefined) => {
      if (snapshot !== undefined) {
        this.applySnapshot(snapshot);
        this.loadAppCatalog(false);
        return;
      }
      this.loadAppCatalog(true);
    }).catch(() => {
      this.loadAppCatalog(true);
    });
  }

  private loadAppCatalog(replaceLayout: boolean): void {
    const catalog = new HarmonyAppCatalogPort();
    catalog.listLaunchableApps().then((apps: DockAppModel[]) => {
      if (apps.length === 0) {
        return;
      }
      this.catalogApps = apps;
      if (replaceLayout) {
        this.dockApps = HOME_STATE.dockFromCatalog(apps);
        this.desktopApps = this.desktopGridFromCatalog(apps);
        this.widgets = HOME_STATE.widgets;
        this.desktopHomePage = 0;
        this.currentPage = 0;
        this.migrateDefaultRightWidgetPlacement();
        this.reflowDesktopAppsForGrid();
        this.desktopPageCountValue = Math.max(1, this.maxDesktopPage() + 1);
        this.reservedEmptyDesktopPages = '';
        this.persistCurrentLayout();
      }
    }).catch(() => {
    });
  }

  private openAppDrawer(): void {
    this.desktopMenuVisible = false;
    this.addDesktopAppPanelVisible = false;
    this.appDrawerQuery = '';
    this.appDrawerSection = '';
    this.recentTasksVisible = false;
    this.notificationPanelVisible = false;
    this.appDrawerVisible = true;
  }

  private closeAppDrawer(): void {
    this.appDrawerQuery = '';
    this.appDrawerSection = '';
    this.appDrawerVisible = false;
  }

  private applySnapshot(snapshot: DesktopLayoutSnapshot): void {
    const needsArrangementMigration = (snapshot.arrangementVersion ?? 0) < DESKTOP_LAYOUT_ARRANGEMENT_VERSION;
    this.dockApps = snapshot.dockApps;
    this.desktopApps = snapshot.desktopApps;
    this.widgets = snapshot.widgets;
    this.catalogApps = snapshot.dockApps;
    this.desktopPageCountValue = Math.max(1, Math.round(snapshot.pageCount ?? 1));
    this.currentPage = Math.max(0, Math.round(snapshot.currentPage ?? 0));
    this.desktopHomePage = Math.max(0, Math.round(snapshot.homePage ?? 0));
    this.reservedEmptyDesktopPages = snapshot.reservedEmptyPages ?? '';
    if (needsArrangementMigration) {
      this.migrateDefaultRightWidgetPlacement();
    }
    this.reflowDesktopAppsForGrid();
    this.syncDesktopPageState();
    if (needsArrangementMigration) {
      this.compactDesktopAppsForGrid();
      this.persistCurrentLayout();
    }
  }

  private visibleDockApps(): DockAppModel[] {
    const limit = Math.max(0, Math.min(20, Math.round(this.maxRunningAppsPortrait)));
    if (limit === 0) {
      return [];
    }
    return this.dockApps.slice(0, limit);
  }

  private recentTaskApps(): DockAppModel[] {
    const visibleApps = this.visibleDockApps();
    const runningApps = visibleApps.filter((app: DockAppModel) => app.running);
    const merged: DockAppModel[] = [];
    runningApps.concat(visibleApps).forEach((app: DockAppModel) => {
      if (merged.find((item: DockAppModel) => item.id === app.id) === undefined) {
        merged.push(app);
      }
    });
    return merged.slice(0, 6);
  }

  private dockTimeLabel(): string {
    return this.dockTimeFormat === '12' ? '9:30' : '21:30';
  }

  private persistCurrentLayout(): void {
    const context = this.hostContext();
    if (context === undefined) {
      return;
    }
    this.syncDesktopPageState();

    const snapshot: DesktopLayoutSnapshot = {
      arrangementVersion: DESKTOP_LAYOUT_ARRANGEMENT_VERSION,
      layoutMode: this.desktopLayoutMode,
      columns: this.effectiveDesktopColumns(),
      rows: this.effectiveDesktopRows(),
      pageCount: this.desktopPageCountValue,
      currentPage: this.currentPage,
      homePage: this.desktopHomePage,
      reservedEmptyPages: this.reservedEmptyDesktopPages,
      dockApps: this.dockApps,
      desktopApps: this.desktopApps,
      widgets: this.widgets,
      updatedAt: Date.now()
    };

    this.layoutStore.save(context, snapshot).catch(() => {
    });
  }

  private hostContext(): common.UIAbilityContext | undefined {
    return this.getUIContext().getHostContext() as common.UIAbilityContext | undefined;
  }

  private launchAppKey(appKey: string): void {
    const app = this.appForKey(appKey);
    if (app === undefined) {
      return;
    }
    this.launchApp(app);
  }

  private launchApp(app: DockAppModel): void {
    this.launchAppWithMode(app, this.launchMode);
  }

  private launchAppWithMode(app: DockAppModel, mode: LaunchMode): void {
    const context = this.hostContext();
    if (context === undefined) {
      return;
    }

    const launcher = new HarmonyAppLaunchPort(context);
    const request: LaunchRequest = {
      bundleName: app.bundleName,
      abilityName: app.abilityName,
      moduleName: app.moduleName,
      windowMode: this.launchWindowModeForMode(mode),
      windowRect: this.launchWindowRectForMode(mode)
    };
    launcher.launch(request).then(() => {
      if (mode !== this.launchMode) {
        this.showDesktopStatus(`${app.name}: ${this.launchModeLabel(mode)}`);
      }
    }).catch(() => {
      this.showDesktopStatus(`${app.name} 启动失败`);
    });
  }

  private launchWindowMode(): number | undefined {
    return this.launchWindowModeForMode(this.launchMode);
  }

  private launchWindowModeForMode(mode: LaunchMode): number | undefined {
    if (mode === LaunchMode.Fullscreen || mode === LaunchMode.Maximized) {
      return AbilityConstant.WindowMode.WINDOW_MODE_FULLSCREEN;
    }
    return undefined;
  }

  private launchWindowRectForMode(mode: LaunchMode): LaunchWindowRect | undefined {
    if (mode !== LaunchMode.Portrait) {
      return undefined;
    }
    const viewportWidth = Math.max(360, this.viewportWidthOrFallbackVp());
    const viewportHeight = Math.max(640, this.viewportHeightVp > 0 ? this.viewportHeightVp : 800);
    const width = Math.round(Math.min(480, Math.max(360, viewportWidth * 0.38)));
    const height = Math.round(Math.min(viewportHeight * 0.9, Math.max(620, width * 1.65)));
    return {
      left: Math.round((viewportWidth - width) / 2),
      top: Math.round((viewportHeight - height) / 2),
      width,
      height
    } as LaunchWindowRect;
  }

  private launchModeLabel(mode: LaunchMode): string {
    if (mode === LaunchMode.Maximized) {
      return '最大化启动';
    }
    if (mode === LaunchMode.Portrait) {
      return '竖屏启动';
    }
    if (mode === LaunchMode.Fullscreen) {
      return '全屏启动';
    }
    return '标准启动';
  }
}
