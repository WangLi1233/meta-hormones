import { HMLifecycleState, HMRouter, HMRouterMgr } from '@hadss/hmrouter';
import {
  FileUtil, UserUtil
} from 'dz_common';
import {
  AppInfo,
  AtomicAppBridge,
  AtomicAppEvent,
  AtomicAppHelper,
  AtomicAppOnBackPress,
  AtomicSDK,
  AtomicSDKConfig,
  AtomicSDKEntryComponent,
  JSInvokerImpl,
  WebDownloadFileImpl,
  WebFileSelectorImpl,
  WebWindowImpl,
  ZWebController
} from 'fatomicwebsdk';
import { common } from '@kit.AbilityKit';
import { LogUtil } from 'dz_common/src/main/ets/utils/LogUtil';
import BuildProfile from 'BuildProfile';
import { SPUtils } from 'dz_common/src/main/ets/utils/SPUtils';

@HMRouter({ pageUrl: "page://TemplatePage", singleton: true })
@ComponentV2
export struct TemplatePage {
  @Local info: AppInfo = new AppInfo()
  @Local helper?: AtomicAppHelper
  appEvent: AtomicAppEvent = new AtomicAppEvent()
  @Local isShowLogin: boolean = true

  aboutToAppear(): void {
    const app01Js: string = FileUtil.getRawFileContentStrSync("templateJs.json")
    this.info = JSON.parse(app01Js) as AppInfo
    AtomicSDK.onCreate(getContext() as common.UIAbilityContext, AtomicSDKConfig
      .create()
      .setEnableOpenInsideSameNav(true)
      .setFrom("durianbb")
      .setDebug(BuildProfile.DEBUG ?? false)
      .setOpenid(async () => {
        return UserUtil.getOpenId()
      }))
    this.appEvent
      .setOnBackHomeClick(() => {
        // HMRouterMgr.pop()
        try {
          this.helper?.getController()?.loadUrl("https://durianbbworld.com/zh")
        } catch (e) {
          LogUtil.e("setOnBackHomeClick", e)
        }
      })
      .setOnBackPress(new AtomicAppOnBackPress())

    HMRouterMgr.getCurrentLifecycleOwner()?.addObserver(HMLifecycleState.onBackPressed, () => {
      try {
        return this.appEvent?.getOnBackPress()?.onBackPress()
      } catch (e) {
        LogUtil.d("CommonWebSDKPage", "奇怪的错误", e)
        return false
      }
    })
  }

  build() {
    Stack() {
      AtomicSDKEntryComponent({
        //enableNavigation: false,
        appInfo: this.info,
        onInitHelper: (navId, controller) => {
          let lController: ZWebController = controller ?? new ZWebController()
          this.helper = new AtomicAppHelper(navId, lController)
          this.helper
            .setEventWebWindowImpl(new WebWindowImpl(navId))
            .setEventJSInvokerImpl(new JSInvokerImpl(lController))
            .setEventFileSelectorImpl(new WebFileSelectorImpl({
              photoOptions: { maxSelectNumber: 1 },
              documentOptions: { maxSelectNumber: 1 }
            }))
            .setEventDownloadFileImpl(new WebDownloadFileImpl())
            .setJSBridgeObj(new AtomicAppBridge(navId))
          return this.helper
        },
        isAsComponent: true,
        appEvent: this.appEvent
      })


    }
    .alignContent(Alignment.TopEnd)
    .width("100%")
    .height("100%")
  }
}
