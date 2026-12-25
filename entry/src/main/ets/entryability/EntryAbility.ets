import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { fileIo } from '@kit.CoreFileKit';

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');
    this.publishLifecycle(true);
  }

  // The engine watches this file: on background it parks rendering and (in a
  // single-player match) freezes the simulation and silences audio; foreground
  // resumes them. Fresh launch always starts as foreground.
  private publishLifecycle(foreground: boolean): void {
    try {
      const path = this.context.getApplicationContext().filesDir + '/vera20k.lifecycle';
      const file = fileIo.openSync(path,
        fileIo.OpenMode.CREATE | fileIo.OpenMode.WRITE_ONLY | fileIo.OpenMode.TRUNC);
      fileIo.writeSync(file.fd, foreground ? 'foreground\n' : 'background\n');
      fileIo.closeSync(file);
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'lifecycle signal failed: %{public}s', JSON.stringify(err));
    }
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // Main window is created, set main page for this ability
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    // Keep the window background transparent so the XComponent native surface,
    // which is composited under the ArkUI layer, is not masked by it.
    try {
      windowStage.getMainWindowSync().setWindowBackgroundColor('#00000000');
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to set window background: %{public}s', JSON.stringify(err));
    }

    // Force landscape orientation for the main window.
    try {
      windowStage.getMainWindowSync().setPreferredOrientation(window.Orientation.LANDSCAPE)
        .catch((error: BusinessError) => {
          hilog.error(DOMAIN, 'testTag', 'Failed to set orientation. Cause: %{public}s', error.message);
        });
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to set orientation: %{public}s', JSON.stringify(err));
    }

    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, 'testTag', 'Succeeded in loading the content.');
      windowStage.getMainWindowSync().setWindowTitle('红色警戒2').catch((error: BusinessError) => {
        hilog.error(DOMAIN, 'testTag', 'Failed to set the window title. Cause: %{public}s', error.message);
      });
    });
  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
    this.publishLifecycle(true);
  }

  onBackground(): void {
    // Ability has back to background
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
    this.publishLifecycle(false);
  }
}