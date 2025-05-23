import { webview } from '@kit.ArkWeb';
import { BaseWebConfig, ILoadIntercept, InterceptHelper, IRequestIntercept, JSMethodData } from 'commonweb';
import { WebViewModel } from '../viewmodel/WebViewModel';
import { Logger, Toast } from 'commonbase';
import { Lifecycle } from '../utils/Lifecycle';
import { WebBridgeType } from '../web/listener/WebBridgeListener';
import { networkErrJudge } from '../web/constant/WebConstant';
import { WebState } from '../web/constant/WebState';
import { paymentService } from '@kit.PaymentKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { bundleManager, common } from '@kit.AbilityKit';
import { call } from '@kit.TelephonyKit';
import { WebGeolocationImpl } from '../utils/WebGeolocationImpl';

const TAG = "WebLayout"

@ComponentV2
export struct WebLayout {
  @Local viewModel: WebViewModel = new WebViewModel()
  @Param webDebug: boolean = false
  @Param listener: Lifecycle = new Lifecycle()
  @Param customUserAgent: string =
    // 'Mozilla/5.0 (iPad; CPU OS 13_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) CriOS/109.0.0.0 Mobile/15E148 Safari/605.1.15';
    // 'Mozilla/5.0 (iPad; Linux; Android 10; CPU iPhone OS 16_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) CriOS/109.0.0.0 Mobile Safari/604.1'
    'Mozilla/5.0 (Linux; U; Android 14; zh-cn; 23127PN0CC Build/UKQ1.230804.001) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/109.0.5414.118 Mobile Safari/537.36'
  @Param config: BaseWebConfig = new BaseWebConfig()
  @Param domStartScript: string = "";
  @Param domEndScript: string = "";
  @Param pageStartScript: string = "";
  @Param pageEndScript: string = "";
  @Param whiteScreenScript: string = "";
  @Param loadInterceptList: ILoadIntercept[] = []
  @Param requestIntercept: IRequestIntercept[] = []
  // @Param scriptsStart: Array<ScriptItem> = [{ script: "", scriptRules: ["*"] }];
  // @Param scriptsEnd: Array<ScriptItem> = [{ script: "", scriptRules: ["*"] }];
  private eventGeolocation?: WebGeolocationImpl = new WebGeolocationImpl()

  isControllerAttached: boolean = false
  private interceptHelper?: InterceptHelper

  private getInterceptHelper(): InterceptHelper {
    if (!this.interceptHelper) {
      this.interceptHelper = {
        context: getContext(),
        uiContext: this.getUIContext(),
        controller: this.config.controller ?? new webview.WebviewController()
      }
    }
    return this.interceptHelper
  }

  dialogController: CustomDialogController | null = null;

  aboutToAppear() {
    if (this.loadInterceptList && this.loadInterceptList.length > 0) {
      this.loadInterceptList.sort((itemA: ILoadIntercept, itemB: ILoadIntercept) => {
        let a = itemA.priority() ?? 0
        let b = itemB.priority() ?? 0
        return b - a
      })
    }
    if (this.requestIntercept && this.requestIntercept.length > 0) {
      this.requestIntercept.sort((itemA, itemB) => {
        let a = itemA.priority() ?? 0
        let b = itemB.priority() ?? 0
        return b - a
      })
    }
    if (this.webDebug) {
      // 配置Web开启调试模式
      try {
        webview.WebviewController.setWebDebuggingAccess(this.webDebug);
      } catch (err) {
      }
    }
    this.config.getJSBridge().setListener({
      callback: (type: string, data: JSMethodData): void => {
        if (type === WebBridgeType.showNetwork) {
          this.viewModel.webState = WebState.networkError
        }
      }
    })
    this.listener.addListener(() => {
      return this.onBackPress()
    })
  }

  build() {
    RelativeContainer() {
      // $rawfile('index.html')
      Web({ src: this.config.src, controller: this.config.controller })
        .zoomAccess(false)
        .metaViewport(true)
        .onlineImageAccess(true)
        .javaScriptAccess(true)
        .domStorageAccess(true)
        .databaseAccess(true)
        .horizontalScrollBarAccess(false)
        .verticalScrollBarAccess(false)
        .geolocationAccess(true)
        .multiWindowAccess(false)
        .allowWindowOpenMethod(true)
        .onWindowNew((event) => {
          if (this.dialogController) {
            this.dialogController.close();
          }
          let popController: webview.WebviewController = new webview.WebviewController();
          this.dialogController = new CustomDialogController({
            builder: NewWebViewComp({ webviewController1: popController })
          })
          this.dialogController.open();
          // 将新窗口对应WebviewController返回给Web内核。
          // 若不调用event.handler.setWebController接口，会造成render进程阻塞。
          // 如果没有创建新窗口，调用event.handler.setWebController接口时设置成null，通知Web没有创建新窗口。
          event.handler.setWebController(popController);
        })
        .allowWindowOpenMethod(false)
        .onLoadIntercept((event: OnLoadInterceptEvent) => {
          Logger.info(TAG, "onLoadIntercept", event.data.getRequestUrl())
          if(event.data.getRequestUrl().includes("tel")){
            if (canIUse('SystemCapability.Applications.Contacts')) {
              Logger.info(TAG, "tel", event.data.getRequestUrl().substring(4))
              call.makeCall(event.data.getRequestUrl().substring(4), (err: BusinessError) => {
                err && Toast.show('未知错误, 稍后重试！')
              })
            } else {
              Logger.info(TAG, "onLoadIntercept", event.data.getRequestUrl())
              Toast.show('该设备暂不支持拨打电话！')
            }
            return true
          }
          const length = this.loadInterceptList?.length ?? 0
          if (this.loadInterceptList && length > 0) {
            for (let i = 0; i < length; i++) {
              return this.loadInterceptList[i]?.onIntercept(this.getInterceptHelper(), event.data) ?? false
            }
          }
          return false
        })
        .onInterceptRequest((event: OnInterceptRequestEvent) => {
          const length = this.requestIntercept?.length ?? 0
          if (this.requestIntercept && length > 0) {
            for (let i = 0; i < length; i++) {
              return this.requestIntercept[i]?.onIntercept(this.getInterceptHelper(), event.request) ?? null
            }
          }
          return null
        })
        .mixedMode(MixedMode.All)
        .darkMode(WebDarkMode.Auto)//开启网页深色模式
          // .javaScriptOnDocumentEnd(this.scriptsEnd)
          // .javaScriptOnDocumentStart(this.scriptsStart)
        .attributeModifier(this.config.getObservedModifier())
        .javaScriptProxy(this.config.getJavaScriptProxy())
        .onPermissionRequest((event) => {
          Logger.debug(TAG, "FUCK", "onPermissionRequest")
        })
        .onGeolocationHide(()=>{
          this.eventGeolocation?.onWebGeolocationHide()
        })
        .onGeolocationShow((event: OnGeolocationShowEvent) => {
          this.eventGeolocation?.onWebGeolocationShow(event)
          Logger.debug(TAG, "FUCK", "onGeolocationShow")
          // this.viewModel.locationStateManage(event)
        })
        .onConsole((event) => {
          if (event) {
            console.log('getMessage:' + event.message.getMessage());
            console.log('getSourceId:' + event.message.getSourceId());
            console.log('getLineNumber:' + event.message.getLineNumber());
            console.log('getMessageLevel:' + event.message.getMessageLevel());
          }
          return false;
        })
        .onPageBegin((event) => {
          this.viewModel.setLoadingProgress(0, true)
          Logger.info(TAG, "onPageBegin", event)
        })
        .onProgressChange((event) => {
          this.viewModel.setLoadingProgress(event.newProgress)
          // Logger.info(TAG, "onProgressChange", event.newProgress)
        })
        .javaScriptOnDocumentStart([{scriptRules: ["*"], script: this.domStartScript}])
        .javaScriptOnDocumentEnd([{scriptRules: ["*"], script: this.domEndScript}])
        .onPageEnd(() => {
          if (this.viewModel.webState != WebState.networkError) {
            this.viewModel.webState = WebState.loadComplete
          }
          Logger.info(TAG, "onPageEnd")
          // 注册对象的名称：jsBridge
          // 交互方法名(同步方法)：bridgeMethod
          // 交互方法名(异步方法)：asyncBridgeMethod
          // 交互的数据类型统一为json对象或者json字符串
          // {
          //   "bridgeCode": 1,//js调用app方法时返回的状态码，1代表成功，0代表失败，比如登录交互，1：登录成功，0：登录失败
          //   "bridgeData": {"userName": "xxx","pwd": "xxx"},//js调用app方法传递的参数
          //   "appMethodName": "login",//js调用app的方法名
          //   "jsMethodName": "test",//app回调js的方法名
          //   "bridgeFlagData": {}//js调用app方法时传递的参数，app回调js方法时原封不动传递给js
          // }
          if (this.pageEndScript) {
            this.config.controller?.runJavaScript(this.pageEndScript)
          }
        })
        .onGeolocationHide(() => {
          Toast.show('用户未同意获取地理位置信息！')
          // LogUtil.w(this.Tag, 'onGeolocationHide', '获取地理位置弹窗被取消')
        })
        .onControllerAttached(() => {
          this.isControllerAttached = true
          try {
            webview.WebCookieManager.putAcceptCookieEnabled(true)
            webview.WebCookieManager.putAcceptThirdPartyCookieEnabled(true)
          } catch (err) {
          }
          // TODO: 这2个api可能造成闪退, 先关闭
          // this.getController()?.enableAdsBlock(true) //暂时先开启
          // this.getController()?.enableSafeBrowsing(true)
          this.getController()?.setCustomUserAgent(this.customUserAgent)

        })
        .onErrorReceive((event) => {
          if (event) {
            Logger.info(TAG, 'getErrorInfo:' + event.error.getErrorInfo());
            Logger.info(TAG, 'getErrorCode:' + event.error.getErrorCode());
            Logger.info(TAG, 'url:' + event.request.getRequestUrl());
            Logger.info(TAG, 'isMainFrame:' + event.request.isMainFrame());
            Logger.info(TAG, 'isRedirect:' + event.request.isRedirect());
          }
          if (event) {
            let result = networkErrJudge(event.error.getErrorInfo())
            if (result/*&& this.errorRetryCount >= maxErrorRetries*/) {
              this.viewModel.webState = WebState.networkError
              // this.handleLoadTimeout()
            }
            Logger.info(TAG, "onErrorReceive", event)
          }
        })
        .layoutWeight(1)
      if (this.viewModel.showProgressBar && this.viewModel.webState != WebState.networkError) {
        Progress({ value: this.viewModel.loadProgress, total: 100, type: ProgressType.Linear })
          .width("100%")
          .height(2)
          .color('#F66F6B')
          .backgroundColor("#00ffffff")
          .alignRules({
            top: { anchor: "__container__", align: VerticalAlign.Top },
            left: { anchor: "__container__", align: HorizontalAlign.Start }
          })
          .onDisAppear(() => {
            this.viewModel.setLoadingProgress(0, false)
          })
      }


      if (this.viewModel.webState == WebState.networkError) {
        this.networkLoadFailed()
      } else if (this.viewModel.webState == WebState.loading) {
        this.loadingView()
      }
    }.layoutWeight(1)
  }

  getController(): webview.WebviewController | undefined {
    return this.config?.controller
  }

  onBackPress(): boolean {
    try {
      let result = this.config.controller?.accessBackward()
      if (result) {
        if (this.isControllerAttached) {
          if (typeof this.config.src == "string" && this.config.src === this.getController()?.getUrl()) {
            this.getController()?.clearHistory()
            return true
          }
        }
        this.getController()?.backOrForward(-1)
        return true
      }
      return false
    } catch (err) {
      return false
    }

  }

  @Builder
  loadingView() {
    LoadingProgress().width(50).height(50).alignRules({
      middle: { anchor: "__container__", align: HorizontalAlign.Center },
      center: { anchor: "__container__", align: VerticalAlign.Center }
    })
  }

  @Builder
  networkLoadFailed() {
    Stack() {
      Column({ space: 10 }) {
        Image($r("app.media.icon_app_failed_network"))
          .width(78)
          .aspectRatio(1)

        Text('网络异常，请点击重试')
          .fontColor('#aaabac')
          .fontSize(12)
          .height(17);
      }
      .width(120)
      .height(117)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
      .onClick((event) => {
        this.config?.controller?.refresh()
        this.viewModel.webState = WebState.loading
      });
    }
    .alignContent(Alignment.Center)
    .width('100%')
    .height('100%')
    .alignRules({
      middle: { anchor: "__container__", align: HorizontalAlign.Center },
      center: { anchor: "__container__", align: VerticalAlign.Center }
    })
    .backgroundColor("#FFFFFFFF")
  }
}


// 在同一page页有两个Web组件。在WebComponent新开窗口时，会跳转到NewWebViewComp。
@CustomDialog
export struct NewWebViewComp {
  controller?: CustomDialogController;
  webviewController1: webview.WebviewController = new webview.WebviewController();

  build() {
    Column() {
      Web({ src: "", controller: this.webviewController1 })
        .javaScriptAccess(true)
        .multiWindowAccess(false)
        .onWindowExit(() => {
          if (this.controller) {
            this.controller.close();
          }
        })
        .onLoadIntercept((event:OnLoadInterceptEvent)=>{
          if(event.data.getRequestUrl().includes("tel")){
            if (canIUse('SystemCapability.Applications.Contacts')) {
              Logger.info(TAG, "tel", event.data.getRequestUrl().substring(4))
              call.makeCall(event.data.getRequestUrl().substring(4), (err: BusinessError) => {
                err && Toast.show('未知错误, 稍后重试！')
              })
            } else {
              Logger.info(TAG, "onLoadIntercept", event.data.getRequestUrl())
              Toast.show('该设备暂不支持拨打电话！')
            }
            return true
          }
          return false
        })
    }
  }
}