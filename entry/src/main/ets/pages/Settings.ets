import { common } from '@kit.AbilityKit';
import { DockAppModel, SmartDockLayoutMode } from '../model/DesktopModels';
import {
  DEFAULT_SMARTDOCK_SETTINGS,
  DisplayThemeMode,
  DockActivationMethod,
  LaunchMode,
  SmartDockSettings
} from '../model/SettingsModels';
import {
  HarmonyAppCatalogPort,
  HarmonySystemSettingsPort,
  HarmonyWallpaperPickerPort
} from '../platform/SmartDockPlatformPorts';
import { SmartDockSettingsStore } from '../storage/SmartDockSettingsStore';
import { SmartDockHomeState } from '../viewmodel/SmartDockHomeState';

const SETTINGS_HOME_STATE = new SmartDockHomeState();

@Entry
@Component
struct Settings {
  @State private desktopDockEnabled: boolean = DEFAULT_SMARTDOCK_SETTINGS.desktopDockEnabled;
  @State private tabletLayoutEnabled: boolean = DEFAULT_SMARTDOCK_SETTINGS.desktopLayoutMode === SmartDockLayoutMode.Tablet;
  @State private dynamicColorEnabled: boolean = DEFAULT_SMARTDOCK_SETTINGS.displayDynamicColor;
  @State private displayThemeMode: DisplayThemeMode = DEFAULT_SMARTDOCK_SETTINGS.displayThemeMode;
  @State private displayAccentColor: string = DEFAULT_SMARTDOCK_SETTINGS.displayAccentColor;
  @State private desktopWallpaperUri: string = DEFAULT_SMARTDOCK_SETTINGS.desktopWallpaperUri;
  @State private tabletDesktopWallpaperUri: string = DEFAULT_SMARTDOCK_SETTINGS.tabletDesktopWallpaperUri;
  @State private desktopColumns: number = DEFAULT_SMARTDOCK_SETTINGS.desktopColumns;
  @State private desktopRows: number = DEFAULT_SMARTDOCK_SETTINGS.desktopRows;
  @State private tabletDesktopColumns: number = DEFAULT_SMARTDOCK_SETTINGS.tabletDesktopColumns;
  @State private tabletDesktopRows: number = DEFAULT_SMARTDOCK_SETTINGS.tabletDesktopRows;
  @State private desktopIconSizeVp: number = DEFAULT_SMARTDOCK_SETTINGS.desktopIconSizeVp;
  @State private desktopLabelSizeSp: number = DEFAULT_SMARTDOCK_SETTINGS.desktopLabelSizeSp;
  @State private singleLineLabels: boolean = DEFAULT_SMARTDOCK_SETTINGS.singleLineLabels;
  @State private appMenuFullscreen: boolean = DEFAULT_SMARTDOCK_SETTINGS.appMenuFullscreen;
  @State private appMenuColumns: number = DEFAULT_SMARTDOCK_SETTINGS.appMenuColumns;
  @State private appMenuWidthVp: number = DEFAULT_SMARTDOCK_SETTINGS.appMenuWidthVp;
  @State private appMenuHeightVp: number = DEFAULT_SMARTDOCK_SETTINGS.appMenuHeightVp;
  @State private centerAppMenu: boolean = DEFAULT_SMARTDOCK_SETTINGS.centerAppMenu;
  @State private launchMode: LaunchMode = DEFAULT_SMARTDOCK_SETTINGS.launchMode;
  @State private rememberLaunchMode: boolean = DEFAULT_SMARTDOCK_SETTINGS.rememberLaunchMode;
  @State private launchGamesFullscreen: boolean = DEFAULT_SMARTDOCK_SETTINGS.launchGamesFullscreen;
  @State private launchNewInstanceSecondary: boolean = DEFAULT_SMARTDOCK_SETTINGS.launchNewInstanceSecondary;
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
  @State private dockActivationMethod: DockActivationMethod = DEFAULT_SMARTDOCK_SETTINGS.dockActivationMethod;
  @State private dockActivationAreaVp: number = DEFAULT_SMARTDOCK_SETTINGS.dockActivationAreaVp;
  @State private handleOpacity: number = DEFAULT_SMARTDOCK_SETTINGS.handleOpacity;
  @State private handlePosition: string = DEFAULT_SMARTDOCK_SETTINGS.handlePosition;
  @State private maxRunningAppsPortrait: number = DEFAULT_SMARTDOCK_SETTINGS.maxRunningAppsPortrait;
  @State private maxRunningAppsLandscape: number = DEFAULT_SMARTDOCK_SETTINGS.maxRunningAppsLandscape;
  @State private centerRunningApps: boolean = DEFAULT_SMARTDOCK_SETTINGS.centerRunningApps;
  @State private dockTimeFormat: string = DEFAULT_SMARTDOCK_SETTINGS.dockTimeFormat;
  @State private keyboardShortcutsEnabled: boolean = DEFAULT_SMARTDOCK_SETTINGS.keyboardShortcutsEnabled;
  @State private keyboardTextEditingEnabled: boolean = DEFAULT_SMARTDOCK_SETTINGS.keyboardTextEditingEnabled;
  @State private keyboardClipboardShortcutsEnabled: boolean = DEFAULT_SMARTDOCK_SETTINGS.keyboardClipboardShortcutsEnabled;
  @State private keyboardSelectAllEnabled: boolean = DEFAULT_SMARTDOCK_SETTINGS.keyboardSelectAllEnabled;
  @State private keyboardCursorShortcutsEnabled: boolean = DEFAULT_SMARTDOCK_SETTINGS.keyboardCursorShortcutsEnabled;
  @State private keyboardWordDeleteEnabled: boolean = DEFAULT_SMARTDOCK_SETTINGS.keyboardWordDeleteEnabled;
  @State private keyboardPageScrollEnabled: boolean = DEFAULT_SMARTDOCK_SETTINGS.keyboardPageScrollEnabled;
  @State private keyboardSpaceScrollEnabled: boolean = DEFAULT_SMARTDOCK_SETTINGS.keyboardSpaceScrollEnabled;
  @State private keyboardTabFocusEnabled: boolean = DEFAULT_SMARTDOCK_SETTINGS.keyboardTabFocusEnabled;
  @State private keyboardDebugEnabled: boolean = DEFAULT_SMARTDOCK_SETTINGS.keyboardDebugEnabled;
  @State private showNotifications: boolean = DEFAULT_SMARTDOCK_SETTINGS.showNotifications;
  @State private notificationDisplayTimeSeconds: number = DEFAULT_SMARTDOCK_SETTINGS.notificationDisplayTimeSeconds;
  @State private showOngoingNotifications: boolean = DEFAULT_SMARTDOCK_SETTINGS.showOngoingNotifications;
  @State private silenceCurrentNotifications: boolean = DEFAULT_SMARTDOCK_SETTINGS.silenceCurrentNotifications;
  @State private enableNotificationPanel: boolean = DEFAULT_SMARTDOCK_SETTINGS.enableNotificationPanel;
  @State private hotCornerTopRightAction: string = DEFAULT_SMARTDOCK_SETTINGS.hotCornerTopRightAction;
  @State private hotCornerBottomRightAction: string = DEFAULT_SMARTDOCK_SETTINGS.hotCornerBottomRightAction;
  @State private hotCornersDelayMs: number = DEFAULT_SMARTDOCK_SETTINGS.hotCornersDelayMs;
  @State private doubleTapAction: string = DEFAULT_SMARTDOCK_SETTINGS.doubleTapAction;
  @State private preferLastDisplay: boolean = DEFAULT_SMARTDOCK_SETTINGS.preferLastDisplay;
  @State private customToasts: boolean = DEFAULT_SMARTDOCK_SETTINGS.customToasts;
  @State private dockHeightVp: number = DEFAULT_SMARTDOCK_SETTINGS.dockHeightVp;
  @State private disableHeadsUp: boolean = DEFAULT_SMARTDOCK_SETTINGS.disableHeadsUp;
  @State private enablePowerMenu: boolean = DEFAULT_SMARTDOCK_SETTINGS.enablePowerMenu;
  @State private allowAppFreeze: boolean = DEFAULT_SMARTDOCK_SETTINGS.allowAppFreeze;
  @State private allowSystemAppUninstall: boolean = DEFAULT_SMARTDOCK_SETTINGS.allowSystemAppUninstall;
  @State private disableTaskbar: boolean = DEFAULT_SMARTDOCK_SETTINGS.disableTaskbar;
  @State private hideNavButtons: boolean = DEFAULT_SMARTDOCK_SETTINGS.hideNavButtons;
  @State private enableTiling: boolean = DEFAULT_SMARTDOCK_SETTINGS.enableTiling;
  @State private enableSoftReboot: boolean = DEFAULT_SMARTDOCK_SETTINGS.enableSoftReboot;
  @State private scaleFactor: number = DEFAULT_SMARTDOCK_SETTINGS.scaleFactor;
  @State private iconPadding: number = DEFAULT_SMARTDOCK_SETTINGS.iconPadding;
  @State private settingsStatusText: string = '';
  @State private settingsCatalogApps: DockAppModel[] = SETTINGS_HOME_STATE.dockApps;
  private readonly settingsStore = new SmartDockSettingsStore();
  private currentSettings: SmartDockSettings = DEFAULT_SMARTDOCK_SETTINGS;

  aboutToAppear(): void {
    const context = this.getUIContext().getHostContext() as common.Context | undefined;
    if (context === undefined) {
      return;
    }
    this.settingsStore.load(context).then((settings: SmartDockSettings) => {
      this.applySettings(settings);
    }).catch(() => {
      this.applySettings(DEFAULT_SMARTDOCK_SETTINGS);
    });
    this.loadSettingsAppCatalog();
  }

  build() {
    Column() {
      Row() {
        Button('Back')
          .height(38)
          .backgroundColor('#252B35')
          .fontColor('#F7F7F8')
          .onClick(() => {
            this.getUIContext().getRouter().back();
          })

        Text('Settings Migration')
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .fontColor('#F7F7F8')
          .margin({ left: 16 })
      }
      .width('100%')
      .padding({ left: 22, right: 22, top: 18, bottom: 12 })

      if (this.settingsStatusText.length > 0) {
        Row() {
          Text(this.settingsStatusText)
            .fontSize(13)
            .fontColor('#FFFFFF')
        }
        .width('90%')
        .padding({ left: 14, right: 14, top: 9, bottom: 9 })
        .backgroundColor('#202733')
        .borderRadius(12)
        .margin({ bottom: 10 })
      }

      List({ space: 12 }) {
        ListItem() { this.SectionHeader('Appearance', 'preferences_appearance.xml + preferences_icon_pack.xml') }
        ListItem() { this.ThemeModeRow() }
        ListItem() { this.SwitchRow('Dynamic color', 'Matches display_dynamic_color.', this.dynamicColorEnabled, (value: boolean) => {
          this.dynamicColorEnabled = value;
          this.persistCurrentSettings();
        }) }
        ListItem() { this.AccentColorRow() }
        ListItem() { this.NumberAdjustRow('Desktop icon size', 'Matches icon_size.', `${Math.round(this.desktopIconSizeVp)}vp`, () => {
          this.desktopIconSizeVp = Math.max(48, this.desktopIconSizeVp - 8);
          this.persistCurrentSettings();
        }, () => {
          this.desktopIconSizeVp = Math.min(80, this.desktopIconSizeVp + 8);
          this.persistCurrentSettings();
        }) }
        ListItem() { this.NumberAdjustRow('Desktop label size', 'Matches desktop_fontsize.', `${Math.round(this.desktopLabelSizeSp)}sp`, () => {
          this.desktopLabelSizeSp = Math.max(10, this.desktopLabelSizeSp - 1);
          this.persistCurrentSettings();
        }, () => {
          this.desktopLabelSizeSp = Math.min(20, this.desktopLabelSizeSp + 1);
          this.persistCurrentSettings();
        }) }
        ListItem() { this.SwitchRow('Single line labels', 'Matches single-line label display.', this.singleLineLabels, (value: boolean) => {
          this.singleLineLabels = value;
          this.persistCurrentSettings();
        }) }
        ListItem() { this.WallpaperPickerRow() }

        ListItem() { this.SectionHeader('Desktop', 'preferences_desktop.xml') }
        ListItem() { this.LayoutModeRow() }
        ListItem() { this.SwitchRow('Desktop Dock', 'Matches desktop_dock_enabled.', this.desktopDockEnabled, (value: boolean) => {
          this.desktopDockEnabled = value;
          this.persistCurrentSettings();
        }) }
        ListItem() { this.NumberAdjustRow(this.gridColumnsTitle(), this.gridColumnsSubtitle(), this.activeGridColumns().toString(), () => {
          this.decreaseGridColumns();
          this.persistCurrentSettings();
        }, () => {
          this.increaseGridColumns();
          this.persistCurrentSettings();
        }) }
        ListItem() { this.NumberAdjustRow(this.gridRowsTitle(), this.gridRowsSubtitle(), this.activeGridRows().toString(), () => {
          this.decreaseGridRows();
          this.persistCurrentSettings();
        }, () => {
          this.increaseGridRows();
          this.persistCurrentSettings();
        }) }
        ListItem() { this.TimeFormatRow() }

        ListItem() { this.SectionHeader('App Menu', 'preferences_app_menu.xml') }
        ListItem() { this.SwitchRow('App menu fullscreen', 'Matches app_menu_fullscreen.', this.appMenuFullscreen, (value: boolean) => {
          this.appMenuFullscreen = value;
          this.persistCurrentSettings();
        }) }
        ListItem() { this.NumberAdjustRow('App menu columns', 'Matches num_columns.', this.appMenuColumns.toString(), () => {
          this.appMenuColumns = Math.max(3, this.appMenuColumns - 1);
          this.persistCurrentSettings();
        }, () => {
          this.appMenuColumns = Math.min(6, this.appMenuColumns + 1);
          this.persistCurrentSettings();
        }) }
        ListItem() { this.NumberAdjustRow('App menu size', 'Matches app_menu_width and app_menu_height.', `${Math.round(this.appMenuWidthVp)} x ${Math.round(this.appMenuHeightVp)}vp`, () => {
          this.appMenuWidthVp = Math.max(360, this.appMenuWidthVp - 40);
          this.appMenuHeightVp = Math.max(360, this.appMenuHeightVp - 40);
          this.persistCurrentSettings();
        }, () => {
          this.appMenuWidthVp = Math.min(900, this.appMenuWidthVp + 40);
          this.appMenuHeightVp = Math.min(900, this.appMenuHeightVp + 40);
          this.persistCurrentSettings();
        }) }
        ListItem() { this.SwitchRow('Centered app menu', 'Matches center_app_menu.', this.centerAppMenu, (value: boolean) => {
          this.centerAppMenu = value;
          this.persistCurrentSettings();
        }) }
        ListItem() { this.LaunchModeRow() }
        ListItem() { this.SwitchRow('Remember launch mode', 'Matches remember_launch_mode.', this.rememberLaunchMode, (value: boolean) => {
          this.rememberLaunchMode = value;
          this.persistCurrentSettings();
        }) }
        ListItem() { this.SwitchRow('Launch games fullscreen', 'Matches launch_games_fullscreen.', this.launchGamesFullscreen, (value: boolean) => {
          this.launchGamesFullscreen = value;
          this.persistCurrentSettings();
        }) }
        ListItem() { this.SwitchRow('New instance on secondary', 'Matches launch_new_instance_secondary.', this.launchNewInstanceSecondary, (value: boolean) => {
          this.launchNewInstanceSecondary = value;
          this.persistCurrentSettings();
        }) }
        ListItem() { this.UserNameRow() }
        ListItem() { this.StatusRow('Menu and user avatars', 'Matches menu_icon_uri and user_icon_uri. File chooser remains platform picker work.', 'Deferred') }
        ListItem() { this.SwitchRow('App hiding grid', 'Matches enable_app_hiding_grid.', this.enableAppHidingGrid, (value: boolean) => {
          this.enableAppHidingGrid = value;
          this.persistCurrentSettings();
        }) }
        if (this.enableAppHidingGrid) {
          ListItem() { this.HiddenAppsRow() }
        }

        ListItem() { this.SectionHeader('Dock', 'preferences_dock.xml') }
        ListItem() { this.NavigationTogglesRow() }
        ListItem() { this.QuickToggleRow() }
        ListItem() { this.ActivationMethodRow() }
        if (this.dockActivationMethod === DockActivationMethod.Swipe) {
          ListItem() { this.NumberAdjustRow('Dock activation area', 'Matches dock_activation_area.', `${Math.round(this.dockActivationAreaVp)}vp`, () => {
            this.dockActivationAreaVp = Math.max(0, this.dockActivationAreaVp - 2);
            this.persistCurrentSettings();
          }, () => {
            this.dockActivationAreaVp = Math.min(40, this.dockActivationAreaVp + 2);
            this.persistCurrentSettings();
          }) }
        }
        if (this.dockActivationMethod === DockActivationMethod.Handle) {
          ListItem() { this.NumberAdjustRow('Handle opacity', 'Matches handle_opacity.', this.handleOpacity.toFixed(1), () => {
            this.handleOpacity = Math.max(0.1, Math.round((this.handleOpacity - 0.1) * 10) / 10);
            this.persistCurrentSettings();
          }, () => {
            this.handleOpacity = Math.min(1, Math.round((this.handleOpacity + 0.1) * 10) / 10);
            this.persistCurrentSettings();
          }) }
          ListItem() { this.HandlePositionRow() }
        }
        ListItem() { this.NumberAdjustRow('Max recent apps portrait', 'Matches max_running_apps.', this.maxRunningAppsPortrait.toString(), () => {
          this.maxRunningAppsPortrait = Math.max(0, this.maxRunningAppsPortrait - 1);
          this.persistCurrentSettings();
        }, () => {
          this.maxRunningAppsPortrait = Math.min(20, this.maxRunningAppsPortrait + 1);
          this.persistCurrentSettings();
        }) }
        ListItem() { this.NumberAdjustRow('Max recent apps landscape', 'Matches max_running_apps_landscape.', this.maxRunningAppsLandscape.toString(), () => {
          this.maxRunningAppsLandscape = Math.max(0, this.maxRunningAppsLandscape - 1);
          this.persistCurrentSettings();
        }, () => {
          this.maxRunningAppsLandscape = Math.min(20, this.maxRunningAppsLandscape + 1);
          this.persistCurrentSettings();
        }) }
        ListItem() { this.SwitchRow('Center running apps', 'Matches center_running_apps.', this.centerRunningApps, (value: boolean) => {
          this.centerRunningApps = value;
          this.persistCurrentSettings();
        }) }

        ListItem() { this.SectionHeader('Notifications', 'preferences_notification.xml') }
        ListItem() { this.SwitchRow('Notification pop-ups', 'Matches show_notifications.', this.showNotifications, (value: boolean) => {
          this.showNotifications = value;
          this.persistCurrentSettings();
        }) }
        ListItem() { this.NumberAdjustRow('Display time', 'Matches notification_display_time.', `${Math.round(this.notificationDisplayTimeSeconds)}s`, () => {
          this.notificationDisplayTimeSeconds = Math.max(1, this.notificationDisplayTimeSeconds - 1);
          this.persistCurrentSettings();
        }, () => {
          this.notificationDisplayTimeSeconds = Math.min(30, this.notificationDisplayTimeSeconds + 1);
          this.persistCurrentSettings();
        }) }
        ListItem() { this.SwitchRow('Show ongoing', 'Matches show_ongoing.', this.showOngoingNotifications, (value: boolean) => {
          this.showOngoingNotifications = value;
          this.persistCurrentSettings();
        }) }
        ListItem() { this.SwitchRow('Silence current app', 'Matches silence_current.', this.silenceCurrentNotifications, (value: boolean) => {
          this.silenceCurrentNotifications = value;
          this.persistCurrentSettings();
        }) }
        ListItem() { this.SwitchRow('Notification panel', 'Matches enable_notif_panel.', this.enableNotificationPanel, (value: boolean) => {
          this.enableNotificationPanel = value;
          this.persistCurrentSettings();
        }) }
        ListItem() { this.StatusRow('Ignored apps', 'App chooser depends on Harmony application picker and notification permission.', 'Deferred') }

        ListItem() { this.SectionHeader('Keyboard', 'preferences_keyboard.xml') }
        ListItem() { this.SwitchRow('Hardware keyboard remapping', 'Matches keyboard_shortcuts_enabled.', this.keyboardShortcutsEnabled, (value: boolean) => {
          this.keyboardShortcutsEnabled = value;
          this.persistCurrentSettings();
        }) }
        ListItem() { this.KeyboardClusterRow() }

        ListItem() { this.SectionHeader('Gestures', 'preferences_hot_corners.xml + preferences_double_tap.xml') }
        ListItem() { this.HotCornerRow('Top right corner', this.hotCornerTopRightAction, (value: string) => {
          this.hotCornerTopRightAction = value;
          this.persistCurrentSettings();
        }) }
        ListItem() { this.HotCornerRow('Bottom right corner', this.hotCornerBottomRightAction, (value: string) => {
          this.hotCornerBottomRightAction = value;
          this.persistCurrentSettings();
        }) }
        ListItem() { this.NumberAdjustRow('Hot corner delay', 'Matches hot_corners_delay.', `${Math.round(this.hotCornersDelayMs)}ms`, () => {
          this.hotCornersDelayMs = Math.max(0, this.hotCornersDelayMs - 50);
          this.persistCurrentSettings();
        }, () => {
          this.hotCornersDelayMs = Math.min(1000, this.hotCornersDelayMs + 50);
          this.persistCurrentSettings();
        }) }
        ListItem() { this.DoubleTapRow() }

        ListItem() { this.SectionHeader('Advanced', 'preferences_advanced.xml') }
        ListItem() { this.SystemDisplaySettingsRow() }
        ListItem() { this.SwitchRow('Prefer last display', 'Matches prefer_last_display.', this.preferLastDisplay, (value: boolean) => {
          this.preferLastDisplay = value;
          this.persistCurrentSettings();
        }) }
        ListItem() { this.SwitchRow('Custom toasts', 'Matches custom_toasts.', this.customToasts, (value: boolean) => {
          this.customToasts = value;
          this.persistCurrentSettings();
        }) }
        ListItem() { this.NumberAdjustRow('Dock height', 'Matches dock_height.', `${Math.round(this.dockHeightVp)}vp`, () => {
          this.dockHeightVp = Math.max(64, this.dockHeightVp - 4);
          this.persistCurrentSettings();
        }, () => {
          this.dockHeightVp = Math.min(120, this.dockHeightVp + 4);
          this.persistCurrentSettings();
        }) }
        ListItem() { this.SwitchRow('Disable heads-up', 'Matches disable_heads_up.', this.disableHeadsUp, (value: boolean) => {
          this.disableHeadsUp = value;
          this.persistCurrentSettings();
        }) }
        ListItem() { this.RootClusterRow() }
        ListItem() { this.NumberAdjustRow('Scale factor', 'Matches scale_factor.', this.scaleFactor.toFixed(1), () => {
          this.scaleFactor = Math.max(0.7, Math.round((this.scaleFactor - 0.1) * 10) / 10);
          this.persistCurrentSettings();
        }, () => {
          this.scaleFactor = Math.min(1.5, Math.round((this.scaleFactor + 0.1) * 10) / 10);
          this.persistCurrentSettings();
        }) }
        ListItem() { this.NumberAdjustRow('Icon padding', 'Matches icon_padding.', this.iconPadding.toString(), () => {
          this.iconPadding = Math.max(0, this.iconPadding - 1);
          this.persistCurrentSettings();
        }, () => {
          this.iconPadding = Math.min(12, this.iconPadding + 1);
          this.persistCurrentSettings();
        }) }
        ListItem() { this.StatusRow('Default apps and sounds', 'App/file chooser rows are mapped as deferred platform pickers.', 'Deferred') }
      }
      .layoutWeight(1)
      .padding({ left: 22, right: 22, bottom: 24 })
    }
    .height('100%')
    .width('100%')
    .backgroundColor('#111318')
  }

  @Builder
  private SectionHeader(title: string, subtitle: string) {
    Column() {
      Text(title)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor('#7DD3FC')
      Text(subtitle)
        .fontSize(11)
        .fontColor('#737B88')
        .margin({ top: 4 })
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .padding({ left: 6, right: 6, top: 10, bottom: 2 })
  }

  @Builder
  private SwitchRow(title: string, subtitle: string, value: boolean, onChange: (value: boolean) => void) {
    Row() {
      Column() {
        Text(title)
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#F7F7F8')
        Text(subtitle)
          .fontSize(13)
          .fontColor('#AAB2C0')
          .margin({ top: 6 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Toggle({ type: ToggleType.Switch, isOn: value })
        .selectedColor(this.displayAccentColor)
        .onChange(onChange)
    }
    .width('100%')
    .padding(18)
    .borderRadius(16)
    .backgroundColor('#1B2028')
    .border({ width: 1, color: '#2B3441' })
  }

  @Builder
  private NumberAdjustRow(title: string, subtitle: string, value: string, onDecrease: () => void, onIncrease: () => void) {
    Column() {
      Text(title)
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#F7F7F8')
      Text(subtitle)
        .fontSize(13)
        .fontColor('#AAB2C0')
        .margin({ top: 6 })

      Row() {
        Blank()
          .layoutWeight(1)

        Button('-')
          .width(44)
          .height(38)
          .fontSize(18)
          .backgroundColor('#252B35')
          .fontColor('#F7F7F8')
          .onClick(onDecrease)

        Text(value)
          .width(132)
          .fontSize(14)
          .textAlign(TextAlign.Center)
          .fontColor('#F7F7F8')

        Button('+')
          .width(44)
          .height(38)
          .fontSize(18)
          .backgroundColor(this.displayAccentColor)
          .fontColor('#FFFFFF')
          .onClick(onIncrease)
      }
      .width('100%')
      .margin({ top: 14 })
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .padding(18)
    .borderRadius(16)
    .backgroundColor('#1B2028')
    .border({ width: 1, color: '#2B3441' })
  }

  @Builder
  private StatusRow(title: string, subtitle: string, status: string) {
    Row() {
      Column() {
        Text(title)
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#F7F7F8')
        Text(subtitle)
          .fontSize(13)
          .fontColor('#AAB2C0')
          .margin({ top: 6 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text(status)
        .fontSize(12)
        .fontColor('#7DD3FC')
    }
    .width('100%')
    .padding(18)
    .borderRadius(16)
    .backgroundColor('#1B2028')
    .border({ width: 1, color: '#2B3441' })
  }

  @Builder
  private ActionRow(title: string, subtitle: string, actionLabel: string, onClick: () => void) {
    Row() {
      Column() {
        Text(title)
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#F7F7F8')
        Text(subtitle)
          .fontSize(13)
          .fontColor('#AAB2C0')
          .margin({ top: 6 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Button(actionLabel)
        .height(38)
        .fontSize(13)
        .backgroundColor(this.displayAccentColor)
        .fontColor('#FFFFFF')
        .onClick(onClick)
    }
    .width('100%')
    .padding(18)
    .borderRadius(16)
    .backgroundColor('#1B2028')
    .border({ width: 1, color: '#2B3441' })
  }

  @Builder
  private WallpaperPickerRow() {
    Column() {
      Text('Wallpaper')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#F7F7F8')
      Text(this.wallpaperStatusLabel())
        .fontSize(13)
        .fontColor('#AAB2C0')
        .margin({ top: 6 })

      Row({ space: 8 }) {
        Button('Desktop')
          .height(36)
          .layoutWeight(1)
          .fontSize(13)
          .backgroundColor('#252B35')
          .fontColor('#F7F7F8')
          .onClick(() => {
            this.chooseWallpaper(false);
          })

        Button('Tablet')
          .height(36)
          .layoutWeight(1)
          .fontSize(13)
          .backgroundColor('#252B35')
          .fontColor('#F7F7F8')
          .onClick(() => {
            this.chooseWallpaper(true);
          })

        Button('Clear')
          .height(36)
          .layoutWeight(1)
          .fontSize(13)
          .backgroundColor('#3A2530')
          .fontColor('#FFB4C8')
          .onClick(() => {
            this.clearWallpaperForCurrentMode();
          })
      }
      .width('100%')
      .margin({ top: 14 })
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .padding(18)
    .borderRadius(16)
    .backgroundColor('#1B2028')
    .border({ width: 1, color: '#2B3441' })
  }

  @Builder
  private ThemeModeRow() {
    this.OptionRow('Light and dark mode', 'Matches display_theme_mode.', () => {
      this.OptionButton('System', this.displayThemeMode === DisplayThemeMode.System, () => {
        this.displayThemeMode = DisplayThemeMode.System;
        this.persistCurrentSettings();
      })
      this.OptionButton('Light', this.displayThemeMode === DisplayThemeMode.Light, () => {
        this.displayThemeMode = DisplayThemeMode.Light;
        this.persistCurrentSettings();
      })
      this.OptionButton('Dark', this.displayThemeMode === DisplayThemeMode.Dark, () => {
        this.displayThemeMode = DisplayThemeMode.Dark;
        this.persistCurrentSettings();
      })
    })
  }

  @Builder
  private AccentColorRow() {
    Column() {
      Text('Accent color')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#F7F7F8')
      Text('Matches display_accent_color.')
        .fontSize(13)
        .fontColor('#AAB2C0')
        .margin({ top: 6 })

      Row() {
        this.ColorButton('#4E8DF7')
        this.ColorButton('#26A69A')
        this.ColorButton('#B388FF')
        this.ColorButton('#FF8A65')
        this.ColorButton('#EF5350')
        this.ColorButton('#7DD3FC')
      }
      .width('100%')
      .margin({ top: 14 })
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .padding(18)
    .borderRadius(16)
    .backgroundColor('#1B2028')
    .border({ width: 1, color: '#2B3441' })
  }

  @Builder
  private ColorButton(color: string) {
    Button('')
      .width(38)
      .height(38)
      .margin({ right: 12 })
      .borderRadius(19)
      .backgroundColor(color)
      .border({ width: this.displayAccentColor === color ? 3 : 0, color: '#FFFFFF' })
      .onClick(() => {
        this.displayAccentColor = color;
        this.persistCurrentSettings();
      })
  }

  private activeGridColumns(): number {
    return this.tabletLayoutEnabled ? this.tabletDesktopColumns : this.desktopColumns;
  }

  private activeGridRows(): number {
    return this.tabletLayoutEnabled ? this.tabletDesktopRows : this.desktopRows;
  }

  private gridColumnsTitle(): string {
    return this.tabletLayoutEnabled ? 'Tablet columns' : 'Desktop columns';
  }

  private gridRowsTitle(): string {
    return this.tabletLayoutEnabled ? 'Tablet rows' : 'Desktop rows';
  }

  private gridColumnsSubtitle(): string {
    return this.tabletLayoutEnabled
      ? 'Matches tablet_desktop_columns; compact screens clamp like Android.'
      : 'Matches desktop_columns.';
  }

  private gridRowsSubtitle(): string {
    return this.tabletLayoutEnabled
      ? 'Matches tablet_desktop_rows; compact screens clamp like Android.'
      : 'Matches desktop_rows.';
  }

  private decreaseGridColumns(): void {
    if (this.tabletLayoutEnabled) {
      this.tabletDesktopColumns = Math.max(3, this.tabletDesktopColumns - 1);
      return;
    }
    this.desktopColumns = Math.max(3, this.desktopColumns - 1);
  }

  private increaseGridColumns(): void {
    if (this.tabletLayoutEnabled) {
      this.tabletDesktopColumns = Math.min(8, this.tabletDesktopColumns + 1);
      return;
    }
    this.desktopColumns = Math.min(8, this.desktopColumns + 1);
  }

  private decreaseGridRows(): void {
    if (this.tabletLayoutEnabled) {
      this.tabletDesktopRows = Math.max(3, this.tabletDesktopRows - 1);
      return;
    }
    this.desktopRows = Math.max(3, this.desktopRows - 1);
  }

  private increaseGridRows(): void {
    if (this.tabletLayoutEnabled) {
      this.tabletDesktopRows = Math.min(7, this.tabletDesktopRows + 1);
      return;
    }
    this.desktopRows = Math.min(7, this.desktopRows + 1);
  }

  @Builder
  private LayoutModeRow() {
    this.OptionRow('Desktop layout mode', 'Matches desktop_layout_mode.', () => {
      this.OptionButton('Desktop', !this.tabletLayoutEnabled, () => {
        this.tabletLayoutEnabled = false;
        this.persistCurrentSettings();
      })
      this.OptionButton('Tablet', this.tabletLayoutEnabled, () => {
        this.tabletLayoutEnabled = true;
        this.persistCurrentSettings();
      })
    })
  }

  @Builder
  private TimeFormatRow() {
    this.OptionRow('Dock time format', 'Matches dock_time_format.', () => {
      this.OptionButton('24-hour', this.dockTimeFormat === '24', () => {
        this.dockTimeFormat = '24';
        this.persistCurrentSettings();
      })
      this.OptionButton('12-hour', this.dockTimeFormat === '12', () => {
        this.dockTimeFormat = '12';
        this.persistCurrentSettings();
      })
    })
  }

  @Builder
  private ActivationMethodRow() {
    this.OptionRow('Activation method', 'Matches activation_method.', () => {
      this.OptionButton('Swipe', this.dockActivationMethod === DockActivationMethod.Swipe, () => {
        this.dockActivationMethod = DockActivationMethod.Swipe;
        this.persistCurrentSettings();
      })
      this.OptionButton('Handle', this.dockActivationMethod === DockActivationMethod.Handle, () => {
        this.dockActivationMethod = DockActivationMethod.Handle;
        this.persistCurrentSettings();
      })
    })
  }

  @Builder
  private HandlePositionRow() {
    this.OptionRow('Handle position', 'Matches handle_position.', () => {
      this.OptionButton('Left', this.handlePosition === 'start', () => {
        this.handlePosition = 'start';
        this.persistCurrentSettings();
      })
      this.OptionButton('Right', this.handlePosition === 'end', () => {
        this.handlePosition = 'end';
        this.persistCurrentSettings();
      })
    })
  }

  @Builder
  private LaunchModeRow() {
    this.OptionRow('Launch mode', 'Matches launch_mode.', () => {
      this.OptionButton('Standard', this.launchMode === LaunchMode.Standard, () => {
        this.launchMode = LaunchMode.Standard;
        this.persistCurrentSettings();
      })
      this.OptionButton('Max', this.launchMode === LaunchMode.Maximized, () => {
        this.launchMode = LaunchMode.Maximized;
        this.persistCurrentSettings();
      })
      this.OptionButton('Portrait', this.launchMode === LaunchMode.Portrait, () => {
        this.launchMode = LaunchMode.Portrait;
        this.persistCurrentSettings();
      })
      this.OptionButton('Full', this.launchMode === LaunchMode.Fullscreen, () => {
        this.launchMode = LaunchMode.Fullscreen;
        this.persistCurrentSettings();
      })
    })
  }

  @Builder
  private UserNameRow() {
    Column() {
      Text('User name')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#F7F7F8')
      Text('Matches user_name and updates the App Drawer header.')
        .fontSize(13)
        .fontColor('#AAB2C0')
        .margin({ top: 6 })

      TextInput({ placeholder: 'User', text: this.userName })
        .height(42)
        .width('100%')
        .fontSize(15)
        .fontColor('#F7F7F8')
        .placeholderColor('#737B88')
        .backgroundColor('#252B35')
        .borderRadius(12)
        .margin({ top: 14 })
        .onChange((value: string) => {
          this.userName = value;
          this.persistCurrentSettings();
        })
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .padding(18)
    .borderRadius(16)
    .backgroundColor('#1B2028')
    .border({ width: 1, color: '#2B3441' })
  }

  @Builder
  private HiddenAppsRow() {
    Column() {
      Row() {
        Column() {
          Text('Hidden apps')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor('#F7F7F8')
          Text(`Matches hidden_apps_grid. ${this.hiddenAppCount()} selected.`)
            .fontSize(13)
            .fontColor('#AAB2C0')
            .margin({ top: 6 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Button('Clear')
          .height(34)
          .fontSize(12)
          .backgroundColor('#252B35')
          .fontColor('#F7F7F8')
          .onClick(() => {
            this.hiddenAppsGrid = '';
            this.persistCurrentSettings();
          })
      }
      .width('100%')

      if (this.hiddenAppOptions().length === 0) {
        Text('No launchable apps available yet')
          .fontSize(13)
          .fontColor('#737B88')
          .margin({ top: 14 })
      } else {
        Scroll() {
          Row({ space: 8 }) {
            ForEach(this.hiddenAppOptions(), (app: DockAppModel) => {
              this.HiddenAppChip(app)
            }, (app: DockAppModel) => app.bundleName)
          }
          .padding({ left: 2, right: 2 })
        }
        .width('100%')
        .margin({ top: 14 })
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
      }
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .padding(18)
    .borderRadius(16)
    .backgroundColor('#1B2028')
    .border({ width: 1, color: '#2B3441' })
  }

  @Builder
  private HiddenAppChip(app: DockAppModel) {
    Row({ space: 8 }) {
      Stack() {
        Text(this.appInitials(app.name))
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
      }
      .width(30)
      .height(30)
      .borderRadius(8)
      .backgroundColor(app.accent)

      Text(app.name)
        .fontSize(13)
        .fontColor('#F7F7F8')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .height(42)
    .padding({ left: 10, right: 12 })
    .borderRadius(13)
    .backgroundColor(this.isHiddenSettingsApp(app) ? this.displayAccentColor : '#252B35')
    .border({ width: 1, color: this.isHiddenSettingsApp(app) ? '#9CC4FF' : '#303847' })
    .onClick(() => {
      this.toggleHiddenApp(app);
    })
  }

  @Builder
  private NavigationTogglesRow() {
    Column() {
      Text('Navigation buttons')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#F7F7F8')
      Text('Matches enable_nav_* preferences.')
        .fontSize(13)
        .fontColor('#AAB2C0')
        .margin({ top: 6 })

      Row() {
        this.ToggleChip('Apps', this.enableNavApps, () => {
          this.enableNavApps = !this.enableNavApps;
          this.persistCurrentSettings();
        })
        this.ToggleChip('Back', this.enableNavBack, () => {
          this.enableNavBack = !this.enableNavBack;
          this.persistCurrentSettings();
        })
        this.ToggleChip('Home', this.enableNavHome, () => {
          this.enableNavHome = !this.enableNavHome;
          this.persistCurrentSettings();
        })
      }
      .width('100%')
      .margin({ top: 14 })

      Row() {
        this.ToggleChip('Recents', this.enableNavRecents, () => {
          this.enableNavRecents = !this.enableNavRecents;
          this.persistCurrentSettings();
        })
        this.ToggleChip('Assist', this.enableNavAssist, () => {
          this.enableNavAssist = !this.enableNavAssist;
          this.persistCurrentSettings();
        })
      }
      .width('100%')
      .margin({ top: 10 })
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .padding(18)
    .borderRadius(16)
    .backgroundColor('#1B2028')
    .border({ width: 1, color: '#2B3441' })
  }

  @Builder
  private QuickToggleRow() {
    Column() {
      Text('Quick buttons')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#F7F7F8')
      Text('Matches enable_qs_* preferences.')
        .fontSize(13)
        .fontColor('#AAB2C0')
        .margin({ top: 6 })

      Row() {
        this.ToggleChip('Notif', this.enableQuickNotifications, () => {
          this.enableQuickNotifications = !this.enableQuickNotifications;
          this.persistCurrentSettings();
        })
        this.ToggleChip('Wi-Fi', this.enableQuickWifi, () => {
          this.enableQuickWifi = !this.enableQuickWifi;
          this.persistCurrentSettings();
        })
        this.ToggleChip('Volume', this.enableQuickVolume, () => {
          this.enableQuickVolume = !this.enableQuickVolume;
          this.persistCurrentSettings();
        })
      }
      .width('100%')
      .margin({ top: 14 })

      Row() {
        this.ToggleChip('Clock', this.enableQuickDate, () => {
          this.enableQuickDate = !this.enableQuickDate;
          this.persistCurrentSettings();
        })
        this.ToggleChip('Pin', this.enableQuickPin, () => {
          this.enableQuickPin = !this.enableQuickPin;
          this.persistCurrentSettings();
        })
        this.ToggleChip('Battery', this.enableQuickBattery, () => {
          this.enableQuickBattery = !this.enableQuickBattery;
          this.persistCurrentSettings();
        })
        this.ToggleChip('Level', this.showBatteryLevel, () => {
          this.showBatteryLevel = !this.showBatteryLevel;
          this.persistCurrentSettings();
        })
      }
      .width('100%')
      .margin({ top: 10 })
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .padding(18)
    .borderRadius(16)
    .backgroundColor('#1B2028')
    .border({ width: 1, color: '#2B3441' })
  }

  @Builder
  private KeyboardClusterRow() {
    Column() {
      Text('Keyboard shortcut groups')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#F7F7F8')
      Text('Matches keyboard_* preferences.')
        .fontSize(13)
        .fontColor('#AAB2C0')
        .margin({ top: 6 })

      Row() {
        this.ToggleChip('Text', this.keyboardTextEditingEnabled, () => {
          this.keyboardTextEditingEnabled = !this.keyboardTextEditingEnabled;
          this.persistCurrentSettings();
        })
        this.ToggleChip('Clipboard', this.keyboardClipboardShortcutsEnabled, () => {
          this.keyboardClipboardShortcutsEnabled = !this.keyboardClipboardShortcutsEnabled;
          this.persistCurrentSettings();
        })
        this.ToggleChip('Select all', this.keyboardSelectAllEnabled, () => {
          this.keyboardSelectAllEnabled = !this.keyboardSelectAllEnabled;
          this.persistCurrentSettings();
        })
      }
      .width('100%')
      .margin({ top: 14 })

      Row() {
        this.ToggleChip('Cursor', this.keyboardCursorShortcutsEnabled, () => {
          this.keyboardCursorShortcutsEnabled = !this.keyboardCursorShortcutsEnabled;
          this.persistCurrentSettings();
        })
        this.ToggleChip('Delete', this.keyboardWordDeleteEnabled, () => {
          this.keyboardWordDeleteEnabled = !this.keyboardWordDeleteEnabled;
          this.persistCurrentSettings();
        })
        this.ToggleChip('Page', this.keyboardPageScrollEnabled, () => {
          this.keyboardPageScrollEnabled = !this.keyboardPageScrollEnabled;
          this.persistCurrentSettings();
        })
      }
      .width('100%')
      .margin({ top: 10 })

      Row() {
        this.ToggleChip('Space', this.keyboardSpaceScrollEnabled, () => {
          this.keyboardSpaceScrollEnabled = !this.keyboardSpaceScrollEnabled;
          this.persistCurrentSettings();
        })
        this.ToggleChip('Tab', this.keyboardTabFocusEnabled, () => {
          this.keyboardTabFocusEnabled = !this.keyboardTabFocusEnabled;
          this.persistCurrentSettings();
        })
        this.ToggleChip('Debug', this.keyboardDebugEnabled, () => {
          this.keyboardDebugEnabled = !this.keyboardDebugEnabled;
          this.persistCurrentSettings();
        })
      }
      .width('100%')
      .margin({ top: 10 })
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .padding(18)
    .borderRadius(16)
    .backgroundColor('#1B2028')
    .border({ width: 1, color: '#2B3441' })
  }

  @Builder
  private HotCornerRow(title: string, selected: string, onSelect: (value: string) => void) {
    this.OptionRow(title, 'Matches NavActionChooserPreference action value.', () => {
      this.OptionButton('None', selected === 'none', () => { onSelect('none'); })
      this.OptionButton('Dock', selected === 'dock', () => { onSelect('dock'); })
      this.OptionButton('Apps', selected === 'apps', () => { onSelect('apps'); })
    })
  }

  @Builder
  private DoubleTapRow() {
    this.OptionRow('Double tap desktop', 'Voice action is deferred; app/layout actions are kept.', () => {
      this.OptionButton('App', this.doubleTapAction === 'app', () => {
        this.doubleTapAction = 'app';
        this.persistCurrentSettings();
      })
      this.OptionButton('Layout', this.doubleTapAction === 'layout', () => {
        this.doubleTapAction = 'layout';
        this.persistCurrentSettings();
      })
      this.OptionButton('None', this.doubleTapAction === 'none', () => {
        this.doubleTapAction = 'none';
        this.persistCurrentSettings();
      })
    })
  }

  @Builder
  private RootClusterRow() {
    Column() {
      Text('Root and secure settings')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#F7F7F8')
      Text('Local switches are migrated; privileged execution still needs device verification.')
        .fontSize(13)
        .fontColor('#AAB2C0')
        .margin({ top: 6 })

      Row() {
        this.ToggleChip('Power', this.enablePowerMenu, () => {
          this.enablePowerMenu = !this.enablePowerMenu;
          this.persistCurrentSettings();
        })
        this.ToggleChip('Freeze', this.allowAppFreeze, () => {
          this.allowAppFreeze = !this.allowAppFreeze;
          this.persistCurrentSettings();
        })
        this.ToggleChip('Uninstall', this.allowSystemAppUninstall, () => {
          this.allowSystemAppUninstall = !this.allowSystemAppUninstall;
          this.persistCurrentSettings();
        })
      }
      .width('100%')
      .margin({ top: 14 })

      Row() {
        this.ToggleChip('Taskbar', this.disableTaskbar, () => {
          this.disableTaskbar = !this.disableTaskbar;
          this.persistCurrentSettings();
        })
        this.ToggleChip('Nav', this.hideNavButtons, () => {
          this.hideNavButtons = !this.hideNavButtons;
          this.persistCurrentSettings();
        })
        this.ToggleChip('Tiling', this.enableTiling, () => {
          this.enableTiling = !this.enableTiling;
          this.persistCurrentSettings();
        })
        this.ToggleChip('Reboot', this.enableSoftReboot, () => {
          this.enableSoftReboot = !this.enableSoftReboot;
          this.persistCurrentSettings();
        })
      }
      .width('100%')
      .margin({ top: 10 })
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .padding(18)
    .borderRadius(16)
    .backgroundColor('#1B2028')
    .border({ width: 1, color: '#2B3441' })
  }

  @Builder
  private OptionRow(title: string, subtitle: string, controls: () => void) {
    Column() {
      Text(title)
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#F7F7F8')
      Text(subtitle)
        .fontSize(13)
        .fontColor('#AAB2C0')
        .margin({ top: 6 })

      Row() {
        controls()
      }
      .width('100%')
      .margin({ top: 14 })
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .padding(18)
    .borderRadius(16)
    .backgroundColor('#1B2028')
    .border({ width: 1, color: '#2B3441' })
  }

  @Builder
  private OptionButton(label: string, selected: boolean, onClick: () => void) {
    Button(label)
      .height(38)
      .fontSize(13)
      .margin({ right: 8 })
      .backgroundColor(selected ? this.displayAccentColor : '#252B35')
      .fontColor('#F7F7F8')
      .onClick(onClick)
  }

  @Builder
  private ToggleChip(label: string, selected: boolean, onClick: () => void) {
    Button(label)
      .height(36)
      .fontSize(12)
      .margin({ right: 8 })
      .backgroundColor(selected ? this.displayAccentColor : '#252B35')
      .fontColor('#F7F7F8')
      .onClick(onClick)
  }

  private wallpaperStatusLabel(): string {
    const desktopStatus = this.desktopWallpaperUri.length > 0 ? 'desktop set' : 'desktop default';
    const tabletStatus = this.tabletDesktopWallpaperUri.length > 0 ? 'tablet set' : 'tablet default';
    return `Harmony photo picker enabled, ${desktopStatus}, ${tabletStatus}. Icon pack provider remains deferred.`;
  }

  @Builder
  private SystemDisplaySettingsRow() {
    this.ActionRow('System display settings', 'Opens Harmony system Settings.', 'Open', () => {
      this.openSystemDisplaySettings();
    })
  }

  private chooseWallpaper(forTablet: boolean): void {
    const picker = new HarmonyWallpaperPickerPort();
    picker.selectImage().then((uri: string) => {
      if (uri.length === 0) {
        this.showSettingsStatus('Wallpaper selection cancelled');
        return;
      }
      if (forTablet) {
        this.tabletDesktopWallpaperUri = uri;
      } else {
        this.desktopWallpaperUri = uri;
      }
      this.persistCurrentSettings();
      this.showSettingsStatus(forTablet ? 'Tablet wallpaper updated' : 'Desktop wallpaper updated');
    }).catch(() => {
      this.showSettingsStatus('Wallpaper picker unavailable');
    });
  }

  private clearWallpaperForCurrentMode(): void {
    if (this.tabletLayoutEnabled) {
      this.tabletDesktopWallpaperUri = '';
      this.showSettingsStatus('Tablet wallpaper reset');
    } else {
      this.desktopWallpaperUri = '';
      this.showSettingsStatus('Desktop wallpaper reset');
    }
    this.persistCurrentSettings();
  }

  private openSystemDisplaySettings(): void {
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext | undefined;
    if (context === undefined) {
      this.showSettingsStatus('Display settings unavailable');
      return;
    }

    const settingsPort = new HarmonySystemSettingsPort(context);
    settingsPort.openDisplaySettings().then((opened: boolean) => {
      if (!opened) {
        this.showSettingsStatus('Display settings unavailable on this image');
      }
    }).catch(() => {
      this.showSettingsStatus('Display settings unavailable on this image');
    });
  }

  private showSettingsStatus(text: string): void {
    this.settingsStatusText = text;
    setTimeout(() => {
      if (this.settingsStatusText === text) {
        this.settingsStatusText = '';
      }
    }, 2200);
  }

  private applySettings(settings: SmartDockSettings): void {
    this.currentSettings = settings;
    this.desktopDockEnabled = settings.desktopDockEnabled;
    this.tabletLayoutEnabled = settings.desktopLayoutMode === SmartDockLayoutMode.Tablet;
    this.dynamicColorEnabled = settings.displayDynamicColor;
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
    this.appMenuFullscreen = settings.appMenuFullscreen;
    this.appMenuColumns = settings.appMenuColumns;
    this.appMenuWidthVp = settings.appMenuWidthVp;
    this.appMenuHeightVp = settings.appMenuHeightVp;
    this.centerAppMenu = settings.centerAppMenu;
    this.launchMode = settings.launchMode;
    this.rememberLaunchMode = settings.rememberLaunchMode;
    this.launchGamesFullscreen = settings.launchGamesFullscreen;
    this.launchNewInstanceSecondary = settings.launchNewInstanceSecondary;
    this.enableAppHidingGrid = settings.enableAppHidingGrid;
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
    this.dockActivationMethod = settings.dockActivationMethod;
    this.dockActivationAreaVp = settings.dockActivationAreaVp;
    this.handleOpacity = settings.handleOpacity;
    this.handlePosition = settings.handlePosition;
    this.maxRunningAppsPortrait = settings.maxRunningAppsPortrait;
    this.maxRunningAppsLandscape = settings.maxRunningAppsLandscape;
    this.centerRunningApps = settings.centerRunningApps;
    this.dockTimeFormat = settings.dockTimeFormat;
    this.keyboardShortcutsEnabled = settings.keyboardShortcutsEnabled;
    this.keyboardTextEditingEnabled = settings.keyboardTextEditingEnabled;
    this.keyboardClipboardShortcutsEnabled = settings.keyboardClipboardShortcutsEnabled;
    this.keyboardSelectAllEnabled = settings.keyboardSelectAllEnabled;
    this.keyboardCursorShortcutsEnabled = settings.keyboardCursorShortcutsEnabled;
    this.keyboardWordDeleteEnabled = settings.keyboardWordDeleteEnabled;
    this.keyboardPageScrollEnabled = settings.keyboardPageScrollEnabled;
    this.keyboardSpaceScrollEnabled = settings.keyboardSpaceScrollEnabled;
    this.keyboardTabFocusEnabled = settings.keyboardTabFocusEnabled;
    this.keyboardDebugEnabled = settings.keyboardDebugEnabled;
    this.showNotifications = settings.showNotifications;
    this.notificationDisplayTimeSeconds = settings.notificationDisplayTimeSeconds;
    this.showOngoingNotifications = settings.showOngoingNotifications;
    this.silenceCurrentNotifications = settings.silenceCurrentNotifications;
    this.enableNotificationPanel = settings.enableNotificationPanel;
    this.hotCornerTopRightAction = settings.hotCornerTopRightAction;
    this.hotCornerBottomRightAction = settings.hotCornerBottomRightAction;
    this.hotCornersDelayMs = settings.hotCornersDelayMs;
    this.doubleTapAction = settings.doubleTapAction;
    this.preferLastDisplay = settings.preferLastDisplay;
    this.customToasts = settings.customToasts;
    this.dockHeightVp = settings.dockHeightVp;
    this.disableHeadsUp = settings.disableHeadsUp;
    this.enablePowerMenu = settings.enablePowerMenu;
    this.allowAppFreeze = settings.allowAppFreeze;
    this.allowSystemAppUninstall = settings.allowSystemAppUninstall;
    this.disableTaskbar = settings.disableTaskbar;
    this.hideNavButtons = settings.hideNavButtons;
    this.enableTiling = settings.enableTiling;
    this.enableSoftReboot = settings.enableSoftReboot;
    this.scaleFactor = settings.scaleFactor;
    this.iconPadding = settings.iconPadding;
    this.hiddenAppsGrid = settings.hiddenAppsGrid;
    this.userName = settings.userName;
  }

  private persistCurrentSettings(): void {
    const context = this.getUIContext().getHostContext() as common.Context | undefined;
    if (context === undefined) {
      return;
    }
    const settings: SmartDockSettings = {
      desktopLayoutMode: this.tabletLayoutEnabled ? SmartDockLayoutMode.Tablet : SmartDockLayoutMode.Desktop,
      desktopDockEnabled: this.desktopDockEnabled,
      displayThemeMode: this.displayThemeMode,
      displayDynamicColor: this.dynamicColorEnabled,
      displayAccentColor: this.displayAccentColor,
      desktopWallpaperUri: this.desktopWallpaperUri,
      tabletDesktopWallpaperUri: this.tabletDesktopWallpaperUri,
      desktopColumns: this.desktopColumns,
      desktopRows: this.desktopRows,
      tabletDesktopColumns: this.tabletDesktopColumns,
      tabletDesktopRows: this.tabletDesktopRows,
      desktopIconSizeVp: this.desktopIconSizeVp,
      desktopLabelSizeSp: this.desktopLabelSizeSp,
      singleLineLabels: this.singleLineLabels,
      lockLandscape: this.currentSettings.lockLandscape,
      dockActivationMethod: this.dockActivationMethod,
      dockActivationAreaVp: this.dockActivationAreaVp,
      handleOpacity: this.handleOpacity,
      handlePosition: this.handlePosition,
      maxRunningAppsPortrait: this.maxRunningAppsPortrait,
      maxRunningAppsLandscape: this.maxRunningAppsLandscape,
      centerRunningApps: this.centerRunningApps,
      dockTimeFormat: this.dockTimeFormat,
      enableNavApps: this.enableNavApps,
      enableNavBack: this.enableNavBack,
      enableNavHome: this.enableNavHome,
      enableNavRecents: this.enableNavRecents,
      enableNavAssist: this.enableNavAssist,
      enableQuickNotifications: this.enableQuickNotifications,
      enableQuickBluetooth: this.enableQuickBluetooth,
      enableQuickBattery: this.enableQuickBattery,
      showBatteryLevel: this.showBatteryLevel,
      enableQuickWifi: this.enableQuickWifi,
      enableQuickVolume: this.enableQuickVolume,
      enableQuickDate: this.enableQuickDate,
      enableQuickPin: this.enableQuickPin,
      appMenuFullscreen: this.appMenuFullscreen,
      appMenuWidthVp: this.appMenuWidthVp,
      appMenuHeightVp: this.appMenuHeightVp,
      appMenuColumns: this.appMenuColumns,
      centerAppMenu: this.centerAppMenu,
      launchNewInstanceSecondary: this.launchNewInstanceSecondary,
      enableAppHidingGrid: this.enableAppHidingGrid,
      hiddenAppsGrid: this.hiddenAppsGrid,
      userName: this.userName,
      menuIconUri: this.currentSettings.menuIconUri,
      userIconUri: this.currentSettings.userIconUri,
      launchMode: this.launchMode,
      rememberLaunchMode: this.rememberLaunchMode,
      launchGamesFullscreen: this.launchGamesFullscreen,
      keyboardShortcutsEnabled: this.keyboardShortcutsEnabled,
      keyboardTextEditingEnabled: this.keyboardTextEditingEnabled,
      keyboardClipboardShortcutsEnabled: this.keyboardClipboardShortcutsEnabled,
      keyboardSelectAllEnabled: this.keyboardSelectAllEnabled,
      keyboardCursorShortcutsEnabled: this.keyboardCursorShortcutsEnabled,
      keyboardWordDeleteEnabled: this.keyboardWordDeleteEnabled,
      keyboardPageScrollEnabled: this.keyboardPageScrollEnabled,
      keyboardSpaceScrollEnabled: this.keyboardSpaceScrollEnabled,
      keyboardTabFocusEnabled: this.keyboardTabFocusEnabled,
      keyboardDebugEnabled: this.keyboardDebugEnabled,
      showNotifications: this.showNotifications,
      notificationDisplayTimeSeconds: this.notificationDisplayTimeSeconds,
      showOngoingNotifications: this.showOngoingNotifications,
      silenceCurrentNotifications: this.silenceCurrentNotifications,
      enableNotificationPanel: this.enableNotificationPanel,
      ignoredNotificationPopups: this.currentSettings.ignoredNotificationPopups,
      ignoredNotificationPanel: this.currentSettings.ignoredNotificationPanel,
      hotCornerTopRightAction: this.hotCornerTopRightAction,
      hotCornerBottomRightAction: this.hotCornerBottomRightAction,
      hotCornersDelayMs: this.hotCornersDelayMs,
      doubleTapAction: this.doubleTapAction,
      preferLastDisplay: this.preferLastDisplay,
      customToasts: this.customToasts,
      dockHeightVp: this.dockHeightVp,
      selectedIconPack: this.currentSettings.selectedIconPack,
      disableHeadsUp: this.disableHeadsUp,
      enablePowerMenu: this.enablePowerMenu,
      allowAppFreeze: this.allowAppFreeze,
      allowSystemAppUninstall: this.allowSystemAppUninstall,
      disableTaskbar: this.disableTaskbar,
      hideNavButtons: this.hideNavButtons,
      enableTiling: this.enableTiling,
      enableSoftReboot: this.enableSoftReboot,
      scaleFactor: this.scaleFactor,
      iconPadding: this.iconPadding
    };
    this.currentSettings = settings;
    this.settingsStore.save(context, settings);
  }

  private loadSettingsAppCatalog(): void {
    const catalog = new HarmonyAppCatalogPort();
    catalog.listLaunchableApps().then((apps: DockAppModel[]) => {
      if (apps.length === 0) {
        this.settingsCatalogApps = this.distinctCatalogApps(SETTINGS_HOME_STATE.dockApps);
        return;
      }
      this.settingsCatalogApps = this.distinctCatalogApps(apps);
    }).catch(() => {
    });
  }

  private distinctCatalogApps(apps: DockAppModel[]): DockAppModel[] {
    const seen = new Set<string>();
    const unique: DockAppModel[] = [];
    apps.forEach((app: DockAppModel) => {
      if (seen.has(app.bundleName)) {
        return;
      }
      seen.add(app.bundleName);
      unique.push(app);
    });
    return unique.sort((left: DockAppModel, right: DockAppModel) => left.name.localeCompare(right.name));
  }

  private hiddenAppOptions(): DockAppModel[] {
    const hiddenKeys = this.hiddenAppKeys();
    return this.settingsCatalogApps.slice().sort((left: DockAppModel, right: DockAppModel) => {
      const leftHidden = hiddenKeys.indexOf(left.bundleName) >= 0 || hiddenKeys.indexOf(left.id) >= 0;
      const rightHidden = hiddenKeys.indexOf(right.bundleName) >= 0 || hiddenKeys.indexOf(right.id) >= 0;
      if (leftHidden !== rightHidden) {
        return leftHidden ? -1 : 1;
      }
      return left.name.localeCompare(right.name);
    });
  }

  private hiddenAppKeys(): string[] {
    if (this.hiddenAppsGrid.trim().length === 0) {
      return [];
    }
    return this.hiddenAppsGrid.split(',').map((item: string) => item.trim()).filter((item: string) => item.length > 0);
  }

  private hiddenAppCount(): number {
    return this.hiddenAppKeys().length;
  }

  private isHiddenSettingsApp(app: DockAppModel): boolean {
    const hiddenKeys = this.hiddenAppKeys();
    return hiddenKeys.indexOf(app.bundleName) >= 0 || hiddenKeys.indexOf(app.id) >= 0;
  }

  private toggleHiddenApp(app: DockAppModel): void {
    const hiddenKeys = this.hiddenAppKeys();
    const existingIndex = hiddenKeys.indexOf(app.bundleName);
    if (existingIndex >= 0) {
      hiddenKeys.splice(existingIndex, 1);
    } else {
      hiddenKeys.push(app.bundleName);
    }
    this.hiddenAppsGrid = hiddenKeys.join(',');
    this.persistCurrentSettings();
  }

  private appInitials(name: string): string {
    const trimmed = name.trim();
    if (trimmed.length === 0) {
      return '?';
    }
    return trimmed.substring(0, 1).toUpperCase();
  }
}
