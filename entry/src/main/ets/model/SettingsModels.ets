import { SmartDockLayoutMode } from './DesktopModels';

export enum DisplayThemeMode {
  System = 'system',
  Light = 'light',
  Dark = 'dark'
}

export enum DockActivationMethod {
  Swipe = 'swipe',
  Handle = 'handle'
}

export enum LaunchMode {
  Standard = 'standard',
  Maximized = 'maximized',
  Portrait = 'portrait',
  Fullscreen = 'fullscreen'
}

export interface SmartDockSettings {
  desktopLayoutMode: SmartDockLayoutMode;
  desktopDockEnabled: boolean;
  displayThemeMode: DisplayThemeMode;
  displayDynamicColor: boolean;
  displayAccentColor: string;
  desktopWallpaperUri: string;
  tabletDesktopWallpaperUri: string;
  desktopColumns: number;
  desktopRows: number;
  tabletDesktopColumns: number;
  tabletDesktopRows: number;
  desktopIconSizeVp: number;
  desktopLabelSizeSp: number;
  singleLineLabels: boolean;
  lockLandscape: boolean;
  dockActivationMethod: DockActivationMethod;
  dockActivationAreaVp: number;
  handleOpacity: number;
  handlePosition: string;
  maxRunningAppsPortrait: number;
  maxRunningAppsLandscape: number;
  centerRunningApps: boolean;
  dockTimeFormat: string;
  enableNavApps: boolean;
  enableNavBack: boolean;
  enableNavHome: boolean;
  enableNavRecents: boolean;
  enableNavAssist: boolean;
  enableQuickNotifications: boolean;
  enableQuickBluetooth: boolean;
  enableQuickBattery: boolean;
  showBatteryLevel: boolean;
  enableQuickWifi: boolean;
  enableQuickVolume: boolean;
  enableQuickDate: boolean;
  enableQuickPin: boolean;
  appMenuFullscreen: boolean;
  appMenuWidthVp: number;
  appMenuHeightVp: number;
  appMenuColumns: number;
  centerAppMenu: boolean;
  launchNewInstanceSecondary: boolean;
  enableAppHidingGrid: boolean;
  hiddenAppsGrid: string;
  userName: string;
  menuIconUri: string;
  userIconUri: string;
  launchMode: LaunchMode;
  rememberLaunchMode: boolean;
  launchGamesFullscreen: boolean;
  keyboardShortcutsEnabled: boolean;
  keyboardTextEditingEnabled: boolean;
  keyboardClipboardShortcutsEnabled: boolean;
  keyboardSelectAllEnabled: boolean;
  keyboardCursorShortcutsEnabled: boolean;
  keyboardWordDeleteEnabled: boolean;
  keyboardPageScrollEnabled: boolean;
  keyboardSpaceScrollEnabled: boolean;
  keyboardTabFocusEnabled: boolean;
  keyboardDebugEnabled: boolean;
  showNotifications: boolean;
  notificationDisplayTimeSeconds: number;
  showOngoingNotifications: boolean;
  silenceCurrentNotifications: boolean;
  enableNotificationPanel: boolean;
  ignoredNotificationPopups: string;
  ignoredNotificationPanel: string;
  hotCornerTopRightAction: string;
  hotCornerBottomRightAction: string;
  hotCornersDelayMs: number;
  doubleTapAction: string;
  preferLastDisplay: boolean;
  customToasts: boolean;
  dockHeightVp: number;
  selectedIconPack: string;
  disableHeadsUp: boolean;
  enablePowerMenu: boolean;
  allowAppFreeze: boolean;
  allowSystemAppUninstall: boolean;
  disableTaskbar: boolean;
  hideNavButtons: boolean;
  enableTiling: boolean;
  enableSoftReboot: boolean;
  scaleFactor: number;
  iconPadding: number;
}

export class AndroidPreferenceKeys {
  static readonly DESKTOP_LAYOUT_MODE: string = 'desktop_layout_mode';
  static readonly DESKTOP_DOCK_ENABLED: string = 'desktop_dock_enabled';
  static readonly DISPLAY_THEME_MODE: string = 'display_theme_mode';
  static readonly DISPLAY_DYNAMIC_COLOR: string = 'display_dynamic_color';
  static readonly DISPLAY_ACCENT_COLOR: string = 'display_accent_color';
  static readonly DESKTOP_WALLPAPER_URI: string = 'desktop_wallpaper_uri';
  static readonly TABLET_DESKTOP_WALLPAPER_URI: string = 'tablet_desktop_wallpaper_uri';
  static readonly DESKTOP_COLUMNS: string = 'desktop_columns';
  static readonly DESKTOP_ROWS: string = 'desktop_rows';
  static readonly TABLET_DESKTOP_COLUMNS: string = 'tablet_desktop_columns';
  static readonly TABLET_DESKTOP_ROWS: string = 'tablet_desktop_rows';
  static readonly DESKTOP_ICON_SIZE: string = 'icon_size';
  static readonly DESKTOP_LABEL_SIZE: string = 'desktop_fontsize';
  static readonly SINGLE_LINE_LABELS: string = 'single_line_labels';
  static readonly LOCK_LANDSCAPE: string = 'lock_landscape';
  static readonly ACTIVATION_METHOD: string = 'activation_method';
  static readonly DOCK_ACTIVATION_AREA: string = 'dock_activation_area';
  static readonly HANDLE_OPACITY: string = 'handle_opacity';
  static readonly HANDLE_POSITION: string = 'handle_position';
  static readonly MAX_RUNNING_APPS: string = 'max_running_apps';
  static readonly MAX_RUNNING_APPS_LANDSCAPE: string = 'max_running_apps_landscape';
  static readonly CENTER_RUNNING_APPS: string = 'center_running_apps';
  static readonly DOCK_TIME_FORMAT: string = 'dock_time_format';
  static readonly ENABLE_NAV_APPS: string = 'enable_nav_apps';
  static readonly ENABLE_NAV_BACK: string = 'enable_nav_back';
  static readonly ENABLE_NAV_HOME: string = 'enable_nav_home';
  static readonly ENABLE_NAV_RECENTS: string = 'enable_nav_recents';
  static readonly ENABLE_NAV_ASSIST: string = 'enable_nav_assist';
  static readonly ENABLE_QS_NOTIF: string = 'enable_qs_notif';
  static readonly ENABLE_QS_BLUETOOTH: string = 'enable_qs_bluetooth';
  static readonly ENABLE_QS_BATTERY: string = 'enable_qs_battery';
  static readonly SHOW_BATTERY_LEVEL: string = 'show_battery_level';
  static readonly ENABLE_QS_WIFI: string = 'enable_qs_wifi';
  static readonly ENABLE_QS_VOL: string = 'enable_qs_vol';
  static readonly ENABLE_QS_DATE: string = 'enable_qs_date';
  static readonly ENABLE_QS_PIN: string = 'enable_qs_pin';
  static readonly APP_MENU_FULLSCREEN: string = 'app_menu_fullscreen';
  static readonly APP_MENU_WIDTH: string = 'app_menu_width';
  static readonly APP_MENU_HEIGHT: string = 'app_menu_height';
  static readonly APP_MENU_COLUMNS: string = 'num_columns';
  static readonly CENTER_APP_MENU: string = 'center_app_menu';
  static readonly LAUNCH_NEW_INSTANCE_SECONDARY: string = 'launch_new_instance_secondary';
  static readonly ENABLE_APP_HIDING_GRID: string = 'enable_app_hiding_grid';
  static readonly HIDDEN_APPS_GRID: string = 'hidden_apps_grid';
  static readonly USER_NAME: string = 'user_name';
  static readonly MENU_ICON_URI: string = 'menu_icon_uri';
  static readonly USER_ICON_URI: string = 'user_icon_uri';
  static readonly LAUNCH_MODE: string = 'launch_mode';
  static readonly REMEMBER_LAUNCH_MODE: string = 'remember_launch_mode';
  static readonly LAUNCH_GAMES_FULLSCREEN: string = 'launch_games_fullscreen';
  static readonly KEYBOARD_SHORTCUTS_ENABLED: string = 'keyboard_shortcuts_enabled';
  static readonly KEYBOARD_TEXT_EDITING_ENABLED: string = 'keyboard_text_editing_enabled';
  static readonly KEYBOARD_CLIPBOARD_SHORTCUTS_ENABLED: string = 'keyboard_clipboard_shortcuts_enabled';
  static readonly KEYBOARD_SELECT_ALL_ENABLED: string = 'keyboard_select_all_enabled';
  static readonly KEYBOARD_CURSOR_SHORTCUTS_ENABLED: string = 'keyboard_cursor_shortcuts_enabled';
  static readonly KEYBOARD_WORD_DELETE_ENABLED: string = 'keyboard_word_delete_enabled';
  static readonly KEYBOARD_PAGE_SCROLL_ENABLED: string = 'keyboard_page_scroll_enabled';
  static readonly KEYBOARD_SPACE_SCROLL_ENABLED: string = 'keyboard_space_scroll_enabled';
  static readonly KEYBOARD_TAB_FOCUS_ENABLED: string = 'keyboard_tab_focus_enabled';
  static readonly KEYBOARD_DEBUG_ENABLED: string = 'keyboard_debug_enabled';
  static readonly SHOW_NOTIFICATIONS: string = 'show_notifications';
  static readonly NOTIFICATION_DISPLAY_TIME: string = 'notification_display_time';
  static readonly SHOW_ONGOING: string = 'show_ongoing';
  static readonly SILENCE_CURRENT: string = 'silence_current';
  static readonly ENABLE_NOTIF_PANEL: string = 'enable_notif_panel';
  static readonly IGNORED_NOTIFICATION_POPUPS: string = 'ignored_notifications_popups';
  static readonly IGNORED_NOTIFICATION_PANEL: string = 'ignored_notifications_panel';
  static readonly HOT_CORNER_TOP_RIGHT: string = 'enable_corner_top_right';
  static readonly HOT_CORNER_BOTTOM_RIGHT: string = 'enable_corner_bottom_right';
  static readonly HOT_CORNERS_DELAY: string = 'hot_corners_delay';
  static readonly DOUBLE_TAP_ACTION: string = 'double_tap_action';
  static readonly PREFER_LAST_DISPLAY: string = 'prefer_last_display';
  static readonly CUSTOM_TOASTS: string = 'custom_toasts';
  static readonly DOCK_HEIGHT: string = 'dock_height';
  static readonly ICON_PACK: string = 'icon_pack';
  static readonly DISABLE_HEADS_UP: string = 'disable_heads_up';
  static readonly ENABLE_POWER_MENU: string = 'enable_power_menu';
  static readonly ALLOW_APP_FREEZE: string = 'allow_app_freeze';
  static readonly ALLOW_SYSAPP_UNINSTALL: string = 'allow_sysapp_uninstall';
  static readonly DISABLE_TASKBAR: string = 'disable_taskbar';
  static readonly HIDE_NAV_BUTTONS: string = 'hide_nav_buttons';
  static readonly ENABLE_TILING: string = 'enable_tiling';
  static readonly ENABLE_SOFT_REBOOT: string = 'enable_soft_reboot';
  static readonly SCALE_FACTOR: string = 'scale_factor';
  static readonly ICON_PADDING: string = 'icon_padding';
}

export const DEFAULT_SMARTDOCK_SETTINGS: SmartDockSettings = {
  desktopLayoutMode: SmartDockLayoutMode.Tablet,
  desktopDockEnabled: true,
  displayThemeMode: DisplayThemeMode.System,
  displayDynamicColor: true,
  displayAccentColor: '#1E7BFF',
  desktopWallpaperUri: '',
  tabletDesktopWallpaperUri: '',
  desktopColumns: 5,
  desktopRows: 5,
  tabletDesktopColumns: 8,
  tabletDesktopRows: 6,
  desktopIconSizeVp: 48,
  desktopLabelSizeSp: 14,
  singleLineLabels: true,
  lockLandscape: false,
  dockActivationMethod: DockActivationMethod.Swipe,
  dockActivationAreaVp: 10,
  handleOpacity: 0.5,
  handlePosition: 'start',
  maxRunningAppsPortrait: 10,
  maxRunningAppsLandscape: 10,
  centerRunningApps: true,
  dockTimeFormat: '24',
  enableNavApps: true,
  enableNavBack: true,
  enableNavHome: true,
  enableNavRecents: true,
  enableNavAssist: false,
  enableQuickNotifications: false,
  enableQuickBluetooth: false,
  enableQuickBattery: false,
  showBatteryLevel: false,
  enableQuickWifi: true,
  enableQuickVolume: true,
  enableQuickDate: true,
  enableQuickPin: true,
  appMenuFullscreen: false,
  appMenuWidthVp: 650,
  appMenuHeightVp: 540,
  appMenuColumns: 5,
  centerAppMenu: false,
  launchNewInstanceSecondary: true,
  enableAppHidingGrid: false,
  hiddenAppsGrid: '',
  userName: '',
  menuIconUri: 'default',
  userIconUri: 'default',
  launchMode: LaunchMode.Standard,
  rememberLaunchMode: true,
  launchGamesFullscreen: true,
  keyboardShortcutsEnabled: true,
  keyboardTextEditingEnabled: true,
  keyboardClipboardShortcutsEnabled: true,
  keyboardSelectAllEnabled: true,
  keyboardCursorShortcutsEnabled: true,
  keyboardWordDeleteEnabled: true,
  keyboardPageScrollEnabled: true,
  keyboardSpaceScrollEnabled: true,
  keyboardTabFocusEnabled: true,
  keyboardDebugEnabled: false,
  showNotifications: true,
  notificationDisplayTimeSeconds: 5,
  showOngoingNotifications: false,
  silenceCurrentNotifications: true,
  enableNotificationPanel: true,
  ignoredNotificationPopups: '',
  ignoredNotificationPanel: '',
  hotCornerTopRightAction: 'none',
  hotCornerBottomRightAction: 'none',
  hotCornersDelayMs: 300,
  doubleTapAction: 'app',
  preferLastDisplay: false,
  customToasts: false,
  dockHeightVp: 84,
  selectedIconPack: 'system',
  disableHeadsUp: false,
  enablePowerMenu: false,
  allowAppFreeze: false,
  allowSystemAppUninstall: false,
  disableTaskbar: false,
  hideNavButtons: false,
  enableTiling: false,
  enableSoftReboot: false,
  scaleFactor: 1,
  iconPadding: 0
};
