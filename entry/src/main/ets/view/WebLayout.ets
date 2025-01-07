import { webview } from '@kit.ArkWeb';
import { BaseWebConfig } from 'commonweb';
import { WebBridge } from '../web/WebBridge';
import { IndexViewModel } from '../viewmodel/IndexViewModel';
import { Logger, Toast } from 'commonbase';
import { HashMap } from '@kit.ArkTS';
import { Lifecycle } from '../utils/Lifecycle';
import { WebBridgeType } from '../web/listener/WebBridgeListener';
import { networkErrJudge } from '../web/constant/WebConstant';
const TAG="WebLayout"
@ComponentV2
export struct WebLayout {
  @Param listener: Lifecycle = new Lifecycle()
  webBridge: WebBridge = new WebBridge()
  isControllerAttached: boolean = false
  url: Resource = $rawfile("index.html")
  // url: string = "https://www.zenhotels.com/?sid=4bb7a1a4-e4bd-4bf4-a329-d07d05b8a85f"
  @Local viewModel: IndexViewModel = new IndexViewModel()
  @Param customUserAgent: string =
    'Mozilla/5.0 (Linux; Android 11; SF5_HW_S3 Build/RQ3A.211001.001; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/83.0.4103.120 Safari/537.36';
  @Param config: BaseWebConfig = new BaseWebConfig()
  controller:webview.WebviewController=new webview.WebviewController()

  // @Param scriptsStart: Array<ScriptItem> = [{ script: "", scriptRules: ["*"] }];
  // @Param scriptsEnd: Array<ScriptItem> = [{ script: "", scriptRules: ["*"] }];

  aboutToAppear() {
    this.webBridge.setListener({
      callback: (type: WebBridgeType, data: Object): void => {
        if (type === WebBridgeType.showNetwork) {
          this.viewModel.errorReceiveState=true
        }
      }
    })
    this.config.init(this.url, this.controller)
    this.config.getAttribute().width("100%").layoutWeight(1)
    this.config.setJSBridgeObj(this.webBridge)

    this.listener.addListener(() => {
      return this.onBackPress()
    })
  }

  build() {
    Column() {
      Text("zenhotels").height(50)
        .fontColor('#FF000000')
        .fontSize(18)
        .fontFamily('HarmonyOS Sans SC-Bold')
        .fontWeight(500).padding({top:6})
      Stack(){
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
          .allowWindowOpenMethod(false)
          .mixedMode(MixedMode.All)
          .darkMode(WebDarkMode.Auto)//开启网页深色模式
            // .javaScriptOnDocumentEnd(this.scriptsEnd)
            // .javaScriptOnDocumentStart(this.scriptsStart)
          .attributeModifier(this.config.getObservedModifier())
          .javaScriptProxy(this.config.getJavaScriptProxy())
          .onGeolocationShow((event: OnGeolocationShowEvent) => {
            event.geolocation.invoke(event.origin, true, true)
            this.viewModel.locationStateManage()
          })
          .onPageEnd(()=>{
            Logger.info(TAG,"onPageEnd")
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
            this.getController()?.enableAdsBlock(true) //暂时先开启
            this.getController()?.enableSafeBrowsing(true)
            this.getController()?.setCustomUserAgent(this.customUserAgent)

          })
          .onErrorReceive((event)=>{
            if (event) {
              this.viewModel.errorReceiveState = networkErrJudge(event.error.getErrorInfo())
              if (this.viewModel.errorReceiveState /*&& this.errorRetryCount >= maxErrorRetries*/) {
                // this.handleLoadTimeout()
              }
              Logger.info(TAG,"onErrorReceive",event)
            }
          })
          .layoutWeight(1)
        if(this.viewModel.errorReceiveState){
          this.networkLoadFailed()
        }
      }.layoutWeight(1)
    }
    .height('100%')
    .width('100%')
  }

  getController(): webview.WebviewController | undefined {
    return this.config?.controller
  }

  onBackPress(): boolean {
    try {
      let result = this.config.controller?.accessBackward()
      if (result) {
        if (this.isControllerAttached) {
          if (typeof this.url=="string"&&this.url === this.getController()?.getUrl()) {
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
  networkLoadFailed() {
    Column() {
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
        this.controller.refresh()
        this.viewModel.errorReceiveState = false
      });
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor("#FFFFFFFF")
  }
}