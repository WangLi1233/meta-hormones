import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { webview } from '@kit.ArkWeb';
import { AppUtil } from 'dz_common/src/main/ets/utils/AppUtil';
import { SPUtils, UserUtil } from 'dz_common';
import { HMRouterMgr } from '@hadss/hmrouter';


export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    HMRouterMgr.init({
      context: this.context
    })
    AppUtil.init(this.context)
    SPUtils.setContext(this.context.getApplicationContext())

    HMRouterMgr.openLog('DEBUG')
    // AtomicDz.onCreate(this.context)
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onCreate');
    webview.WebviewController.initializeWebEngine()
    AppStorage.setOrCreate("SDK_PARENT_FROM", (want?.parameters?.["ohos.aafwk.param.callerBundleName"] ?? "") as string)

  }
  onNewWant(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    AppStorage.setOrCreate("SDK_PARENT_FROM", (want?.parameters?.["ohos.aafwk.param.callerBundleName"] ?? "") as string)
    
  }
  onDestroy(): void {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // Main window is created, set main page for this ability
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    // let flag: boolean = SPUtils.getBoolean(SPKey.privacyAuthInfo, false)

    // let url = flag ? 'pages/Index' : 'pages/PrivacyPage'

    windowStage.loadContent('pages/MainPage', (err) => {
      if (err.code) {
        hilog.error(0x0000, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err) ?? '');
        return;
      }
      AppUtil.setStatusBar()
      hilog.info(0x0000, 'testTag', 'Succeeded in loading the content.');
    });
  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    UserUtil.loginWithHuaweiID()
    // Ability has brought to foreground
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onBackground');
  }
}
