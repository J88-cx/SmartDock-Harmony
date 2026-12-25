import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (error) {
      hilog.warn(DOMAIN, 'testTag', 'Failed to set color mode. Cause: %{public}s', JSON.stringify(error));
    }
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // Main window is created, set main page for this ability
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      this.configureImmersiveWindow(windowStage);
      hilog.info(DOMAIN, 'testTag', 'Succeeded in loading the content.');
    });
  }

  private configureImmersiveWindow(windowStage: window.WindowStage): void {
    try {
      const mainWindow = windowStage.getMainWindowSync();
      mainWindow.setWindowLayoutFullScreen(true).catch((error: Error) => {
        hilog.warn(DOMAIN, 'testTag', 'Failed to enable full-screen layout. Cause: %{public}s', JSON.stringify(error));
      });
      mainWindow.setWindowSystemBarEnable([]).catch((error: Error) => {
        hilog.warn(DOMAIN, 'testTag', 'Failed to hide system bars. Cause: %{public}s', JSON.stringify(error));
      });
      mainWindow.setSpecificSystemBarEnabled('status', false, false).catch((error: Error) => {
        hilog.warn(DOMAIN, 'testTag', 'Failed to hide status bar. Cause: %{public}s', JSON.stringify(error));
      });
      mainWindow.setSpecificSystemBarEnabled('navigation', false, false).catch((error: Error) => {
        hilog.warn(DOMAIN, 'testTag', 'Failed to hide navigation bar. Cause: %{public}s', JSON.stringify(error));
      });
      mainWindow.setSpecificSystemBarEnabled('navigationIndicator', false, false).catch((error: Error) => {
        hilog.warn(DOMAIN, 'testTag', 'Failed to hide navigation indicator. Cause: %{public}s', JSON.stringify(error));
      });
      mainWindow.setWindowSystemBarProperties({
        statusBarColor: '#00000000',
        navigationBarColor: '#00000000',
        statusBarContentColor: '#FFFFFFFF',
        navigationBarContentColor: '#FFFFFFFF',
        isStatusBarLightIcon: false,
        isNavigationBarLightIcon: false,
        enableStatusBarAnimation: false,
        enableNavigationBarAnimation: false
      }).catch((error: Error) => {
        hilog.warn(DOMAIN, 'testTag', 'Failed to set transparent system bars. Cause: %{public}s', JSON.stringify(error));
      });
    } catch (error) {
      hilog.warn(DOMAIN, 'testTag', 'Failed to configure immersive window. Cause: %{public}s', JSON.stringify(error));
    }
  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
  }
}
