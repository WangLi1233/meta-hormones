import {
  AppLaunchInfo,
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
import { promptAction } from '@kit.ArkUI';
import { CommonWebSDKViewModel } from '../viewModel/CommonWebSDKViewModel';
import { HMLifecycleState, HMRouter, HMRouterMgr } from '@hadss/hmrouter';
import { LogUtil } from 'dz_common/src/main/ets/utils/LogUtil';

const TAG: string = 'CommonAppSDKPage'


@HMRouter({ pageUrl: 'page://HomePage' })
@ComponentV2
export struct CommonAppSDKPage {
  /**
   * @des 几乎所有的SDK实现都在AtomicAppHelper或者通过其中转，请谨慎操作
   * @author ZhangYiChi
   * @date 2025/4/7 14:23
   */

  @Local viewModel: CommonWebSDKViewModel = new CommonWebSDKViewModel()
  @Local launchInfo?: AppLaunchInfo = {
    id: "1894589853927133186",
    appName: "新加坡环球影城",
    appIcon: "https://cdn.chujingservice.com/file/3a89aef5256d1599ef5a14e4fbcc36d0.png",
    launchIcon: "https://cdn.chujingservice.com/file/aa4da683b4046b3bb4bfc20543b5dc83.gif",
    url: "page://SgUniversalStudioPage",
    typeName: "",
    type: "",
    abilityName: "",
    appCoding: "app_ussingapore"
  }
  @Local helper?: AtomicAppHelper
  appEvent: AtomicAppEvent = new AtomicAppEvent()

  aboutToAppear(): void {
    if (!this.launchInfo) {
      promptAction.showToast({ message: "意料之外的问题" })
      return
    }

    AtomicSDK.onCreate(getContext() as common.UIAbilityContext, new AtomicSDKConfig())
    this.appEvent
      .setOnBackHomeClick(() => {
        HMRouterMgr.pop()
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
        launchInfo: this.launchInfo,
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
            .setEventDownloadFileImpl(new WebDownloadFileImpl())/**
             .addLoadIntercepts([new AlipayLoadIntercept(), new CallLoadIntercept(), new HttpCheckerIntercept()])/**
             * @des 所有提供给JS侧的逻辑，不设置这个所有的SDK桥接不生效
             * @author ZhangYiChi
             * @date 2025/4/2 15:37
             */
            .setJSBridgeObj(new AtomicAppBridge(navId))
          return this.helper
        },
        getAppInfo: async (helper, launchInfo: AppLaunchInfo) => {
          return await this.viewModel.getWebConfigInfo(helper, launchInfo)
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