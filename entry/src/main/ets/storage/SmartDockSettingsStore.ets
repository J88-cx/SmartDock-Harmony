import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { SmartDockLayoutMode } from '../model/DesktopModels';
import {
  AndroidPreferenceKeys,
  DEFAULT_SMARTDOCK_SETTINGS,
  DisplayThemeMode,
  DockActivationMethod,
  LaunchMode,
  SmartDockSettings
} from '../model/SettingsModels';

const STORE_NAME = 'smartdock_settings';

export class SmartDockSettingsStore {
  async load(context: common.Context): Promise<SmartDockSettings> {
    try {
      const store = await preferences.getPreferences(context, { name: STORE_NAME });

      return {
        desktopLayoutMode: this.layoutMode(await store.get(AndroidPreferenceKeys.DESKTOP_LAYOUT_MODE, DEFAULT_SMARTDOCK_SETTINGS.desktopLayoutMode)),
        desktopDockEnabled: this.booleanValue(await store.get(AndroidPreferenceKeys.DESKTOP_DOCK_ENABLED, DEFAULT_SMARTDOCK_SETTINGS.desktopDockEnabled), DEFAULT_SMARTDOCK_SETTINGS.desktopDockEnabled),
        displayThemeMode: this.themeMode(await store.get(AndroidPreferenceKeys.DISPLAY_THEME_MODE, DEFAULT_SMARTDOCK_SETTINGS.displayThemeMode)),
        displayDynamicColor: this.booleanValue(await store.get(AndroidPreferenceKeys.DISPLAY_DYNAMIC_COLOR, DEFAULT_SMARTDOCK_SETTINGS.displayDynamicColor), DEFAULT_SMARTDOCK_SETTINGS.displayDynamicColor),
        displayAccentColor: this.stringValue(await store.get(AndroidPreferenceKeys.DISPLAY_ACCENT_COLOR, DEFAULT_SMARTDOCK_SETTINGS.displayAccentColor), DEFAULT_SMARTDOCK_SETTINGS.displayAccentColor),
        desktopWallpaperUri: this.stringValue(await store.get(AndroidPreferenceKeys.DESKTOP_WALLPAPER_URI, DEFAULT_SMARTDOCK_SETTINGS.desktopWallpaperUri), DEFAULT_SMARTDOCK_SETTINGS.desktopWallpaperUri),
        tabletDesktopWallpaperUri: this.stringValue(await store.get(AndroidPreferenceKeys.TABLET_DESKTOP_WALLPAPER_URI, DEFAULT_SMARTDOCK_SETTINGS.tabletDesktopWallpaperUri), DEFAULT_SMARTDOCK_SETTINGS.tabletDesktopWallpaperUri),
        desktopColumns: this.numberValue(await store.get(AndroidPreferenceKeys.DESKTOP_COLUMNS, DEFAULT_SMARTDOCK_SETTINGS.desktopColumns.toString()), DEFAULT_SMARTDOCK_SETTINGS.desktopColumns),
        desktopRows: this.numberValue(await store.get(AndroidPreferenceKeys.DESKTOP_ROWS, DEFAULT_SMARTDOCK_SETTINGS.desktopRows.toString()), DEFAULT_SMARTDOCK_SETTINGS.desktopRows),
        tabletDesktopColumns: this.numberValue(await store.get(AndroidPreferenceKeys.TABLET_DESKTOP_COLUMNS, DEFAULT_SMARTDOCK_SETTINGS.tabletDesktopColumns.toString()), DEFAULT_SMARTDOCK_SETTINGS.tabletDesktopColumns),
        tabletDesktopRows: this.numberValue(await store.get(AndroidPreferenceKeys.TABLET_DESKTOP_ROWS, DEFAULT_SMARTDOCK_SETTINGS.tabletDesktopRows.toString()), DEFAULT_SMARTDOCK_SETTINGS.tabletDesktopRows),
        desktopIconSizeVp: this.numberValue(await store.get(AndroidPreferenceKeys.DESKTOP_ICON_SIZE, DEFAULT_SMARTDOCK_SETTINGS.desktopIconSizeVp.toString()), DEFAULT_SMARTDOCK_SETTINGS.desktopIconSizeVp),
        desktopLabelSizeSp: this.numberValue(await store.get(AndroidPreferenceKeys.DESKTOP_LABEL_SIZE, DEFAULT_SMARTDOCK_SETTINGS.desktopLabelSizeSp.toString()), DEFAULT_SMARTDOCK_SETTINGS.desktopLabelSizeSp),
        singleLineLabels: this.booleanValue(await store.get(AndroidPreferenceKeys.SINGLE_LINE_LABELS, DEFAULT_SMARTDOCK_SETTINGS.singleLineLabels), DEFAULT_SMARTDOCK_SETTINGS.singleLineLabels),
        lockLandscape: this.booleanValue(await store.get(AndroidPreferenceKeys.LOCK_LANDSCAPE, DEFAULT_SMARTDOCK_SETTINGS.lockLandscape), DEFAULT_SMARTDOCK_SETTINGS.lockLandscape),
        dockActivationMethod: this.activationMethod(await store.get(AndroidPreferenceKeys.ACTIVATION_METHOD, DEFAULT_SMARTDOCK_SETTINGS.dockActivationMethod)),
        dockActivationAreaVp: this.numberValue(await store.get(AndroidPreferenceKeys.DOCK_ACTIVATION_AREA, DEFAULT_SMARTDOCK_SETTINGS.dockActivationAreaVp.toString()), DEFAULT_SMARTDOCK_SETTINGS.dockActivationAreaVp),
        handleOpacity: this.numberValue(await store.get(AndroidPreferenceKeys.HANDLE_OPACITY, DEFAULT_SMARTDOCK_SETTINGS.handleOpacity.toString()), DEFAULT_SMARTDOCK_SETTINGS.handleOpacity),
        handlePosition: this.stringValue(await store.get(AndroidPreferenceKeys.HANDLE_POSITION, DEFAULT_SMARTDOCK_SETTINGS.handlePosition), DEFAULT_SMARTDOCK_SETTINGS.handlePosition),
        maxRunningAppsPortrait: this.numberValue(await store.get(AndroidPreferenceKeys.MAX_RUNNING_APPS, DEFAULT_SMARTDOCK_SETTINGS.maxRunningAppsPortrait.toString()), DEFAULT_SMARTDOCK_SETTINGS.maxRunningAppsPortrait),
        maxRunningAppsLandscape: this.numberValue(await store.get(AndroidPreferenceKeys.MAX_RUNNING_APPS_LANDSCAPE, DEFAULT_SMARTDOCK_SETTINGS.maxRunningAppsLandscape.toString()), DEFAULT_SMARTDOCK_SETTINGS.maxRunningAppsLandscape),
        centerRunningApps: this.booleanValue(await store.get(AndroidPreferenceKeys.CENTER_RUNNING_APPS, DEFAULT_SMARTDOCK_SETTINGS.centerRunningApps), DEFAULT_SMARTDOCK_SETTINGS.centerRunningApps),
        dockTimeFormat: this.stringValue(await store.get(AndroidPreferenceKeys.DOCK_TIME_FORMAT, DEFAULT_SMARTDOCK_SETTINGS.dockTimeFormat), DEFAULT_SMARTDOCK_SETTINGS.dockTimeFormat),
        enableNavApps: this.booleanValue(await store.get(AndroidPreferenceKeys.ENABLE_NAV_APPS, DEFAULT_SMARTDOCK_SETTINGS.enableNavApps), DEFAULT_SMARTDOCK_SETTINGS.enableNavApps),
        enableNavBack: this.booleanValue(await store.get(AndroidPreferenceKeys.ENABLE_NAV_BACK, DEFAULT_SMARTDOCK_SETTINGS.enableNavBack), DEFAULT_SMARTDOCK_SETTINGS.enableNavBack),
        enableNavHome: this.booleanValue(await store.get(AndroidPreferenceKeys.ENABLE_NAV_HOME, DEFAULT_SMARTDOCK_SETTINGS.enableNavHome), DEFAULT_SMARTDOCK_SETTINGS.enableNavHome),
        enableNavRecents: this.booleanValue(await store.get(AndroidPreferenceKeys.ENABLE_NAV_RECENTS, DEFAULT_SMARTDOCK_SETTINGS.enableNavRecents), DEFAULT_SMARTDOCK_SETTINGS.enableNavRecents),
        enableNavAssist: this.booleanValue(await store.get(AndroidPreferenceKeys.ENABLE_NAV_ASSIST, DEFAULT_SMARTDOCK_SETTINGS.enableNavAssist), DEFAULT_SMARTDOCK_SETTINGS.enableNavAssist),
        enableQuickNotifications: this.booleanValue(await store.get(AndroidPreferenceKeys.ENABLE_QS_NOTIF, DEFAULT_SMARTDOCK_SETTINGS.enableQuickNotifications), DEFAULT_SMARTDOCK_SETTINGS.enableQuickNotifications),
        enableQuickBluetooth: this.booleanValue(await store.get(AndroidPreferenceKeys.ENABLE_QS_BLUETOOTH, DEFAULT_SMARTDOCK_SETTINGS.enableQuickBluetooth), DEFAULT_SMARTDOCK_SETTINGS.enableQuickBluetooth),
        enableQuickBattery: this.booleanValue(await store.get(AndroidPreferenceKeys.ENABLE_QS_BATTERY, DEFAULT_SMARTDOCK_SETTINGS.enableQuickBattery), DEFAULT_SMARTDOCK_SETTINGS.enableQuickBattery),
        showBatteryLevel: this.booleanValue(await store.get(AndroidPreferenceKeys.SHOW_BATTERY_LEVEL, DEFAULT_SMARTDOCK_SETTINGS.showBatteryLevel), DEFAULT_SMARTDOCK_SETTINGS.showBatteryLevel),
        enableQuickWifi: this.booleanValue(await store.get(AndroidPreferenceKeys.ENABLE_QS_WIFI, DEFAULT_SMARTDOCK_SETTINGS.enableQuickWifi), DEFAULT_SMARTDOCK_SETTINGS.enableQuickWifi),
        enableQuickVolume: this.booleanValue(await store.get(AndroidPreferenceKeys.ENABLE_QS_VOL, DEFAULT_SMARTDOCK_SETTINGS.enableQuickVolume), DEFAULT_SMARTDOCK_SETTINGS.enableQuickVolume),
        enableQuickDate: this.booleanValue(await store.get(AndroidPreferenceKeys.ENABLE_QS_DATE, DEFAULT_SMARTDOCK_SETTINGS.enableQuickDate), DEFAULT_SMARTDOCK_SETTINGS.enableQuickDate),
        enableQuickPin: this.booleanValue(await store.get(AndroidPreferenceKeys.ENABLE_QS_PIN, DEFAULT_SMARTDOCK_SETTINGS.enableQuickPin), DEFAULT_SMARTDOCK_SETTINGS.enableQuickPin),
        appMenuFullscreen: this.booleanValue(await store.get(AndroidPreferenceKeys.APP_MENU_FULLSCREEN, DEFAULT_SMARTDOCK_SETTINGS.appMenuFullscreen), DEFAULT_SMARTDOCK_SETTINGS.appMenuFullscreen),
        appMenuWidthVp: this.numberValue(await store.get(AndroidPreferenceKeys.APP_MENU_WIDTH, DEFAULT_SMARTDOCK_SETTINGS.appMenuWidthVp.toString()), DEFAULT_SMARTDOCK_SETTINGS.appMenuWidthVp),
        appMenuHeightVp: this.numberValue(await store.get(AndroidPreferenceKeys.APP_MENU_HEIGHT, DEFAULT_SMARTDOCK_SETTINGS.appMenuHeightVp.toString()), DEFAULT_SMARTDOCK_SETTINGS.appMenuHeightVp),
        appMenuColumns: this.numberValue(await store.get(AndroidPreferenceKeys.APP_MENU_COLUMNS, DEFAULT_SMARTDOCK_SETTINGS.appMenuColumns.toString()), DEFAULT_SMARTDOCK_SETTINGS.appMenuColumns),
        centerAppMenu: this.booleanValue(await store.get(AndroidPreferenceKeys.CENTER_APP_MENU, DEFAULT_SMARTDOCK_SETTINGS.centerAppMenu), DEFAULT_SMARTDOCK_SETTINGS.centerAppMenu),
        launchNewInstanceSecondary: this.booleanValue(await store.get(AndroidPreferenceKeys.LAUNCH_NEW_INSTANCE_SECONDARY, DEFAULT_SMARTDOCK_SETTINGS.launchNewInstanceSecondary), DEFAULT_SMARTDOCK_SETTINGS.launchNewInstanceSecondary),
        enableAppHidingGrid: this.booleanValue(await store.get(AndroidPreferenceKeys.ENABLE_APP_HIDING_GRID, DEFAULT_SMARTDOCK_SETTINGS.enableAppHidingGrid), DEFAULT_SMARTDOCK_SETTINGS.enableAppHidingGrid),
        hiddenAppsGrid: this.stringValue(await store.get(AndroidPreferenceKeys.HIDDEN_APPS_GRID, DEFAULT_SMARTDOCK_SETTINGS.hiddenAppsGrid), DEFAULT_SMARTDOCK_SETTINGS.hiddenAppsGrid),
        userName: this.stringValue(await store.get(AndroidPreferenceKeys.USER_NAME, DEFAULT_SMARTDOCK_SETTINGS.userName), DEFAULT_SMARTDOCK_SETTINGS.userName),
        menuIconUri: this.stringValue(await store.get(AndroidPreferenceKeys.MENU_ICON_URI, DEFAULT_SMARTDOCK_SETTINGS.menuIconUri), DEFAULT_SMARTDOCK_SETTINGS.menuIconUri),
        userIconUri: this.stringValue(await store.get(AndroidPreferenceKeys.USER_ICON_URI, DEFAULT_SMARTDOCK_SETTINGS.userIconUri), DEFAULT_SMARTDOCK_SETTINGS.userIconUri),
        launchMode: this.launchMode(await store.get(AndroidPreferenceKeys.LAUNCH_MODE, DEFAULT_SMARTDOCK_SETTINGS.launchMode)),
        rememberLaunchMode: this.booleanValue(await store.get(AndroidPreferenceKeys.REMEMBER_LAUNCH_MODE, DEFAULT_SMARTDOCK_SETTINGS.rememberLaunchMode), DEFAULT_SMARTDOCK_SETTINGS.rememberLaunchMode),
        launchGamesFullscreen: this.booleanValue(await store.get(AndroidPreferenceKeys.LAUNCH_GAMES_FULLSCREEN, DEFAULT_SMARTDOCK_SETTINGS.launchGamesFullscreen), DEFAULT_SMARTDOCK_SETTINGS.launchGamesFullscreen),
        keyboardShortcutsEnabled: this.booleanValue(await store.get(AndroidPreferenceKeys.KEYBOARD_SHORTCUTS_ENABLED, DEFAULT_SMARTDOCK_SETTINGS.keyboardShortcutsEnabled), DEFAULT_SMARTDOCK_SETTINGS.keyboardShortcutsEnabled),
        keyboardTextEditingEnabled: this.booleanValue(await store.get(AndroidPreferenceKeys.KEYBOARD_TEXT_EDITING_ENABLED, DEFAULT_SMARTDOCK_SETTINGS.keyboardTextEditingEnabled), DEFAULT_SMARTDOCK_SETTINGS.keyboardTextEditingEnabled),
        keyboardClipboardShortcutsEnabled: this.booleanValue(await store.get(AndroidPreferenceKeys.KEYBOARD_CLIPBOARD_SHORTCUTS_ENABLED, DEFAULT_SMARTDOCK_SETTINGS.keyboardClipboardShortcutsEnabled), DEFAULT_SMARTDOCK_SETTINGS.keyboardClipboardShortcutsEnabled),
        keyboardSelectAllEnabled: this.booleanValue(await store.get(AndroidPreferenceKeys.KEYBOARD_SELECT_ALL_ENABLED, DEFAULT_SMARTDOCK_SETTINGS.keyboardSelectAllEnabled), DEFAULT_SMARTDOCK_SETTINGS.keyboardSelectAllEnabled),
        keyboardCursorShortcutsEnabled: this.booleanValue(await store.get(AndroidPreferenceKeys.KEYBOARD_CURSOR_SHORTCUTS_ENABLED, DEFAULT_SMARTDOCK_SETTINGS.keyboardCursorShortcutsEnabled), DEFAULT_SMARTDOCK_SETTINGS.keyboardCursorShortcutsEnabled),
        keyboardWordDeleteEnabled: this.booleanValue(await store.get(AndroidPreferenceKeys.KEYBOARD_WORD_DELETE_ENABLED, DEFAULT_SMARTDOCK_SETTINGS.keyboardWordDeleteEnabled), DEFAULT_SMARTDOCK_SETTINGS.keyboardWordDeleteEnabled),
        keyboardPageScrollEnabled: this.booleanValue(await store.get(AndroidPreferenceKeys.KEYBOARD_PAGE_SCROLL_ENABLED, DEFAULT_SMARTDOCK_SETTINGS.keyboardPageScrollEnabled), DEFAULT_SMARTDOCK_SETTINGS.keyboardPageScrollEnabled),
        keyboardSpaceScrollEnabled: this.booleanValue(await store.get(AndroidPreferenceKeys.KEYBOARD_SPACE_SCROLL_ENABLED, DEFAULT_SMARTDOCK_SETTINGS.keyboardSpaceScrollEnabled), DEFAULT_SMARTDOCK_SETTINGS.keyboardSpaceScrollEnabled),
        keyboardTabFocusEnabled: this.booleanValue(await store.get(AndroidPreferenceKeys.KEYBOARD_TAB_FOCUS_ENABLED, DEFAULT_SMARTDOCK_SETTINGS.keyboardTabFocusEnabled), DEFAULT_SMARTDOCK_SETTINGS.keyboardTabFocusEnabled),
        keyboardDebugEnabled: this.booleanValue(await store.get(AndroidPreferenceKeys.KEYBOARD_DEBUG_ENABLED, DEFAULT_SMARTDOCK_SETTINGS.keyboardDebugEnabled), DEFAULT_SMARTDOCK_SETTINGS.keyboardDebugEnabled),
        showNotifications: this.booleanValue(await store.get(AndroidPreferenceKeys.SHOW_NOTIFICATIONS, DEFAULT_SMARTDOCK_SETTINGS.showNotifications), DEFAULT_SMARTDOCK_SETTINGS.showNotifications),
        notificationDisplayTimeSeconds: this.numberValue(await store.get(AndroidPreferenceKeys.NOTIFICATION_DISPLAY_TIME, DEFAULT_SMARTDOCK_SETTINGS.notificationDisplayTimeSeconds.toString()), DEFAULT_SMARTDOCK_SETTINGS.notificationDisplayTimeSeconds),
        showOngoingNotifications: this.booleanValue(await store.get(AndroidPreferenceKeys.SHOW_ONGOING, DEFAULT_SMARTDOCK_SETTINGS.showOngoingNotifications), DEFAULT_SMARTDOCK_SETTINGS.showOngoingNotifications),
        silenceCurrentNotifications: this.booleanValue(await store.get(AndroidPreferenceKeys.SILENCE_CURRENT, DEFAULT_SMARTDOCK_SETTINGS.silenceCurrentNotifications), DEFAULT_SMARTDOCK_SETTINGS.silenceCurrentNotifications),
        enableNotificationPanel: this.booleanValue(await store.get(AndroidPreferenceKeys.ENABLE_NOTIF_PANEL, DEFAULT_SMARTDOCK_SETTINGS.enableNotificationPanel), DEFAULT_SMARTDOCK_SETTINGS.enableNotificationPanel),
        ignoredNotificationPopups: this.stringValue(await store.get(AndroidPreferenceKeys.IGNORED_NOTIFICATION_POPUPS, DEFAULT_SMARTDOCK_SETTINGS.ignoredNotificationPopups), DEFAULT_SMARTDOCK_SETTINGS.ignoredNotificationPopups),
        ignoredNotificationPanel: this.stringValue(await store.get(AndroidPreferenceKeys.IGNORED_NOTIFICATION_PANEL, DEFAULT_SMARTDOCK_SETTINGS.ignoredNotificationPanel), DEFAULT_SMARTDOCK_SETTINGS.ignoredNotificationPanel),
        hotCornerTopRightAction: this.stringValue(await store.get(AndroidPreferenceKeys.HOT_CORNER_TOP_RIGHT, DEFAULT_SMARTDOCK_SETTINGS.hotCornerTopRightAction), DEFAULT_SMARTDOCK_SETTINGS.hotCornerTopRightAction),
        hotCornerBottomRightAction: this.stringValue(await store.get(AndroidPreferenceKeys.HOT_CORNER_BOTTOM_RIGHT, DEFAULT_SMARTDOCK_SETTINGS.hotCornerBottomRightAction), DEFAULT_SMARTDOCK_SETTINGS.hotCornerBottomRightAction),
        hotCornersDelayMs: this.numberValue(await store.get(AndroidPreferenceKeys.HOT_CORNERS_DELAY, DEFAULT_SMARTDOCK_SETTINGS.hotCornersDelayMs.toString()), DEFAULT_SMARTDOCK_SETTINGS.hotCornersDelayMs),
        doubleTapAction: this.stringValue(await store.get(AndroidPreferenceKeys.DOUBLE_TAP_ACTION, DEFAULT_SMARTDOCK_SETTINGS.doubleTapAction), DEFAULT_SMARTDOCK_SETTINGS.doubleTapAction),
        preferLastDisplay: this.booleanValue(await store.get(AndroidPreferenceKeys.PREFER_LAST_DISPLAY, DEFAULT_SMARTDOCK_SETTINGS.preferLastDisplay), DEFAULT_SMARTDOCK_SETTINGS.preferLastDisplay),
        customToasts: this.booleanValue(await store.get(AndroidPreferenceKeys.CUSTOM_TOASTS, DEFAULT_SMARTDOCK_SETTINGS.customToasts), DEFAULT_SMARTDOCK_SETTINGS.customToasts),
        dockHeightVp: this.numberValue(await store.get(AndroidPreferenceKeys.DOCK_HEIGHT, DEFAULT_SMARTDOCK_SETTINGS.dockHeightVp.toString()), DEFAULT_SMARTDOCK_SETTINGS.dockHeightVp),
        selectedIconPack: this.stringValue(await store.get(AndroidPreferenceKeys.ICON_PACK, DEFAULT_SMARTDOCK_SETTINGS.selectedIconPack), DEFAULT_SMARTDOCK_SETTINGS.selectedIconPack),
        disableHeadsUp: this.booleanValue(await store.get(AndroidPreferenceKeys.DISABLE_HEADS_UP, DEFAULT_SMARTDOCK_SETTINGS.disableHeadsUp), DEFAULT_SMARTDOCK_SETTINGS.disableHeadsUp),
        enablePowerMenu: this.booleanValue(await store.get(AndroidPreferenceKeys.ENABLE_POWER_MENU, DEFAULT_SMARTDOCK_SETTINGS.enablePowerMenu), DEFAULT_SMARTDOCK_SETTINGS.enablePowerMenu),
        allowAppFreeze: this.booleanValue(await store.get(AndroidPreferenceKeys.ALLOW_APP_FREEZE, DEFAULT_SMARTDOCK_SETTINGS.allowAppFreeze), DEFAULT_SMARTDOCK_SETTINGS.allowAppFreeze),
        allowSystemAppUninstall: this.booleanValue(await store.get(AndroidPreferenceKeys.ALLOW_SYSAPP_UNINSTALL, DEFAULT_SMARTDOCK_SETTINGS.allowSystemAppUninstall), DEFAULT_SMARTDOCK_SETTINGS.allowSystemAppUninstall),
        disableTaskbar: this.booleanValue(await store.get(AndroidPreferenceKeys.DISABLE_TASKBAR, DEFAULT_SMARTDOCK_SETTINGS.disableTaskbar), DEFAULT_SMARTDOCK_SETTINGS.disableTaskbar),
        hideNavButtons: this.booleanValue(await store.get(AndroidPreferenceKeys.HIDE_NAV_BUTTONS, DEFAULT_SMARTDOCK_SETTINGS.hideNavButtons), DEFAULT_SMARTDOCK_SETTINGS.hideNavButtons),
        enableTiling: this.booleanValue(await store.get(AndroidPreferenceKeys.ENABLE_TILING, DEFAULT_SMARTDOCK_SETTINGS.enableTiling), DEFAULT_SMARTDOCK_SETTINGS.enableTiling),
        enableSoftReboot: this.booleanValue(await store.get(AndroidPreferenceKeys.ENABLE_SOFT_REBOOT, DEFAULT_SMARTDOCK_SETTINGS.enableSoftReboot), DEFAULT_SMARTDOCK_SETTINGS.enableSoftReboot),
        scaleFactor: this.numberValue(await store.get(AndroidPreferenceKeys.SCALE_FACTOR, DEFAULT_SMARTDOCK_SETTINGS.scaleFactor.toString()), DEFAULT_SMARTDOCK_SETTINGS.scaleFactor),
        iconPadding: this.numberValue(await store.get(AndroidPreferenceKeys.ICON_PADDING, DEFAULT_SMARTDOCK_SETTINGS.iconPadding.toString()), DEFAULT_SMARTDOCK_SETTINGS.iconPadding)
      };
    } catch (_) {
      return DEFAULT_SMARTDOCK_SETTINGS;
    }
  }

  async save(context: common.Context, settings: SmartDockSettings): Promise<void> {
    try {
      const store = await preferences.getPreferences(context, { name: STORE_NAME });
      await store.put(AndroidPreferenceKeys.DESKTOP_LAYOUT_MODE, settings.desktopLayoutMode);
      await store.put(AndroidPreferenceKeys.DESKTOP_DOCK_ENABLED, settings.desktopDockEnabled);
      await store.put(AndroidPreferenceKeys.DISPLAY_THEME_MODE, settings.displayThemeMode);
      await store.put(AndroidPreferenceKeys.DISPLAY_DYNAMIC_COLOR, settings.displayDynamicColor);
      await store.put(AndroidPreferenceKeys.DISPLAY_ACCENT_COLOR, settings.displayAccentColor);
      await store.put(AndroidPreferenceKeys.DESKTOP_WALLPAPER_URI, settings.desktopWallpaperUri);
      await store.put(AndroidPreferenceKeys.TABLET_DESKTOP_WALLPAPER_URI, settings.tabletDesktopWallpaperUri);
      await store.put(AndroidPreferenceKeys.DESKTOP_COLUMNS, settings.desktopColumns.toString());
      await store.put(AndroidPreferenceKeys.DESKTOP_ROWS, settings.desktopRows.toString());
      await store.put(AndroidPreferenceKeys.TABLET_DESKTOP_COLUMNS, settings.tabletDesktopColumns.toString());
      await store.put(AndroidPreferenceKeys.TABLET_DESKTOP_ROWS, settings.tabletDesktopRows.toString());
      await store.put(AndroidPreferenceKeys.DESKTOP_ICON_SIZE, settings.desktopIconSizeVp.toString());
      await store.put(AndroidPreferenceKeys.DESKTOP_LABEL_SIZE, settings.desktopLabelSizeSp.toString());
      await store.put(AndroidPreferenceKeys.SINGLE_LINE_LABELS, settings.singleLineLabels);
      await store.put(AndroidPreferenceKeys.LOCK_LANDSCAPE, settings.lockLandscape);
      await store.put(AndroidPreferenceKeys.ACTIVATION_METHOD, settings.dockActivationMethod);
      await store.put(AndroidPreferenceKeys.DOCK_ACTIVATION_AREA, settings.dockActivationAreaVp.toString());
      await store.put(AndroidPreferenceKeys.HANDLE_OPACITY, settings.handleOpacity.toString());
      await store.put(AndroidPreferenceKeys.HANDLE_POSITION, settings.handlePosition);
      await store.put(AndroidPreferenceKeys.MAX_RUNNING_APPS, settings.maxRunningAppsPortrait.toString());
      await store.put(AndroidPreferenceKeys.MAX_RUNNING_APPS_LANDSCAPE, settings.maxRunningAppsLandscape.toString());
      await store.put(AndroidPreferenceKeys.CENTER_RUNNING_APPS, settings.centerRunningApps);
      await store.put(AndroidPreferenceKeys.DOCK_TIME_FORMAT, settings.dockTimeFormat);
      await store.put(AndroidPreferenceKeys.ENABLE_NAV_APPS, settings.enableNavApps);
      await store.put(AndroidPreferenceKeys.ENABLE_NAV_BACK, settings.enableNavBack);
      await store.put(AndroidPreferenceKeys.ENABLE_NAV_HOME, settings.enableNavHome);
      await store.put(AndroidPreferenceKeys.ENABLE_NAV_RECENTS, settings.enableNavRecents);
      await store.put(AndroidPreferenceKeys.ENABLE_NAV_ASSIST, settings.enableNavAssist);
      await store.put(AndroidPreferenceKeys.ENABLE_QS_NOTIF, settings.enableQuickNotifications);
      await store.put(AndroidPreferenceKeys.ENABLE_QS_BLUETOOTH, settings.enableQuickBluetooth);
      await store.put(AndroidPreferenceKeys.ENABLE_QS_BATTERY, settings.enableQuickBattery);
      await store.put(AndroidPreferenceKeys.SHOW_BATTERY_LEVEL, settings.showBatteryLevel);
      await store.put(AndroidPreferenceKeys.ENABLE_QS_WIFI, settings.enableQuickWifi);
      await store.put(AndroidPreferenceKeys.ENABLE_QS_VOL, settings.enableQuickVolume);
      await store.put(AndroidPreferenceKeys.ENABLE_QS_DATE, settings.enableQuickDate);
      await store.put(AndroidPreferenceKeys.ENABLE_QS_PIN, settings.enableQuickPin);
      await store.put(AndroidPreferenceKeys.APP_MENU_FULLSCREEN, settings.appMenuFullscreen);
      await store.put(AndroidPreferenceKeys.APP_MENU_WIDTH, settings.appMenuWidthVp.toString());
      await store.put(AndroidPreferenceKeys.APP_MENU_HEIGHT, settings.appMenuHeightVp.toString());
      await store.put(AndroidPreferenceKeys.APP_MENU_COLUMNS, settings.appMenuColumns.toString());
      await store.put(AndroidPreferenceKeys.CENTER_APP_MENU, settings.centerAppMenu);
      await store.put(AndroidPreferenceKeys.LAUNCH_NEW_INSTANCE_SECONDARY, settings.launchNewInstanceSecondary);
      await store.put(AndroidPreferenceKeys.ENABLE_APP_HIDING_GRID, settings.enableAppHidingGrid);
      await store.put(AndroidPreferenceKeys.HIDDEN_APPS_GRID, settings.hiddenAppsGrid);
      await store.put(AndroidPreferenceKeys.USER_NAME, settings.userName);
      await store.put(AndroidPreferenceKeys.MENU_ICON_URI, settings.menuIconUri);
      await store.put(AndroidPreferenceKeys.USER_ICON_URI, settings.userIconUri);
      await store.put(AndroidPreferenceKeys.LAUNCH_MODE, settings.launchMode);
      await store.put(AndroidPreferenceKeys.REMEMBER_LAUNCH_MODE, settings.rememberLaunchMode);
      await store.put(AndroidPreferenceKeys.LAUNCH_GAMES_FULLSCREEN, settings.launchGamesFullscreen);
      await store.put(AndroidPreferenceKeys.KEYBOARD_SHORTCUTS_ENABLED, settings.keyboardShortcutsEnabled);
      await store.put(AndroidPreferenceKeys.KEYBOARD_TEXT_EDITING_ENABLED, settings.keyboardTextEditingEnabled);
      await store.put(AndroidPreferenceKeys.KEYBOARD_CLIPBOARD_SHORTCUTS_ENABLED, settings.keyboardClipboardShortcutsEnabled);
      await store.put(AndroidPreferenceKeys.KEYBOARD_SELECT_ALL_ENABLED, settings.keyboardSelectAllEnabled);
      await store.put(AndroidPreferenceKeys.KEYBOARD_CURSOR_SHORTCUTS_ENABLED, settings.keyboardCursorShortcutsEnabled);
      await store.put(AndroidPreferenceKeys.KEYBOARD_WORD_DELETE_ENABLED, settings.keyboardWordDeleteEnabled);
      await store.put(AndroidPreferenceKeys.KEYBOARD_PAGE_SCROLL_ENABLED, settings.keyboardPageScrollEnabled);
      await store.put(AndroidPreferenceKeys.KEYBOARD_SPACE_SCROLL_ENABLED, settings.keyboardSpaceScrollEnabled);
      await store.put(AndroidPreferenceKeys.KEYBOARD_TAB_FOCUS_ENABLED, settings.keyboardTabFocusEnabled);
      await store.put(AndroidPreferenceKeys.KEYBOARD_DEBUG_ENABLED, settings.keyboardDebugEnabled);
      await store.put(AndroidPreferenceKeys.SHOW_NOTIFICATIONS, settings.showNotifications);
      await store.put(AndroidPreferenceKeys.NOTIFICATION_DISPLAY_TIME, settings.notificationDisplayTimeSeconds.toString());
      await store.put(AndroidPreferenceKeys.SHOW_ONGOING, settings.showOngoingNotifications);
      await store.put(AndroidPreferenceKeys.SILENCE_CURRENT, settings.silenceCurrentNotifications);
      await store.put(AndroidPreferenceKeys.ENABLE_NOTIF_PANEL, settings.enableNotificationPanel);
      await store.put(AndroidPreferenceKeys.IGNORED_NOTIFICATION_POPUPS, settings.ignoredNotificationPopups);
      await store.put(AndroidPreferenceKeys.IGNORED_NOTIFICATION_PANEL, settings.ignoredNotificationPanel);
      await store.put(AndroidPreferenceKeys.HOT_CORNER_TOP_RIGHT, settings.hotCornerTopRightAction);
      await store.put(AndroidPreferenceKeys.HOT_CORNER_BOTTOM_RIGHT, settings.hotCornerBottomRightAction);
      await store.put(AndroidPreferenceKeys.HOT_CORNERS_DELAY, settings.hotCornersDelayMs.toString());
      await store.put(AndroidPreferenceKeys.DOUBLE_TAP_ACTION, settings.doubleTapAction);
      await store.put(AndroidPreferenceKeys.PREFER_LAST_DISPLAY, settings.preferLastDisplay);
      await store.put(AndroidPreferenceKeys.CUSTOM_TOASTS, settings.customToasts);
      await store.put(AndroidPreferenceKeys.DOCK_HEIGHT, settings.dockHeightVp.toString());
      await store.put(AndroidPreferenceKeys.ICON_PACK, settings.selectedIconPack);
      await store.put(AndroidPreferenceKeys.DISABLE_HEADS_UP, settings.disableHeadsUp);
      await store.put(AndroidPreferenceKeys.ENABLE_POWER_MENU, settings.enablePowerMenu);
      await store.put(AndroidPreferenceKeys.ALLOW_APP_FREEZE, settings.allowAppFreeze);
      await store.put(AndroidPreferenceKeys.ALLOW_SYSAPP_UNINSTALL, settings.allowSystemAppUninstall);
      await store.put(AndroidPreferenceKeys.DISABLE_TASKBAR, settings.disableTaskbar);
      await store.put(AndroidPreferenceKeys.HIDE_NAV_BUTTONS, settings.hideNavButtons);
      await store.put(AndroidPreferenceKeys.ENABLE_TILING, settings.enableTiling);
      await store.put(AndroidPreferenceKeys.ENABLE_SOFT_REBOOT, settings.enableSoftReboot);
      await store.put(AndroidPreferenceKeys.SCALE_FACTOR, settings.scaleFactor.toString());
      await store.put(AndroidPreferenceKeys.ICON_PADDING, settings.iconPadding.toString());
      await store.flush();
    } catch (_) {
    }
  }

  private stringValue(value: preferences.ValueType, fallback: string): string {
    return typeof value === 'string' ? value : fallback;
  }

  private booleanValue(value: preferences.ValueType, fallback: boolean): boolean {
    return typeof value === 'boolean' ? value : fallback;
  }

  private numberValue(value: preferences.ValueType, fallback: number): number {
    if (typeof value === 'number') {
      return value;
    }
    if (typeof value === 'string') {
      const parsed = Number(value);
      return Number.isNaN(parsed) ? fallback : parsed;
    }
    return fallback;
  }

  private layoutMode(value: preferences.ValueType): SmartDockLayoutMode {
    return value === SmartDockLayoutMode.Tablet ? SmartDockLayoutMode.Tablet : SmartDockLayoutMode.Desktop;
  }

  private themeMode(value: preferences.ValueType): DisplayThemeMode {
    if (value === DisplayThemeMode.Light) {
      return DisplayThemeMode.Light;
    }
    if (value === DisplayThemeMode.Dark) {
      return DisplayThemeMode.Dark;
    }
    return DisplayThemeMode.System;
  }

  private activationMethod(value: preferences.ValueType): DockActivationMethod {
    return value === DockActivationMethod.Handle ? DockActivationMethod.Handle : DockActivationMethod.Swipe;
  }

  private launchMode(value: preferences.ValueType): LaunchMode {
    if (value === LaunchMode.Maximized) {
      return LaunchMode.Maximized;
    }
    if (value === LaunchMode.Portrait) {
      return LaunchMode.Portrait;
    }
    if (value === LaunchMode.Fullscreen) {
      return LaunchMode.Fullscreen;
    }
    return LaunchMode.Standard;
  }
}
