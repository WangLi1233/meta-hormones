import { webview } from '@kit.ArkWeb';
import { BaseWebConfig } from 'commonweb';
import { WebBridge } from '../web/WebBridge';
import { IndexViewModel } from '../viewmodel/IndexViewModel';
import { Logger, Toast } from 'commonbase';
import { HashMap } from '@kit.ArkTS';
import { Lifecycle } from '../utils/Lifecycle';

@ComponentV2
export struct WebLayout {
  @Param listener: Lifecycle = new Lifecycle()
  webBridge: WebBridge = new WebBridge()
  isControllerAttached: boolean = false
  url: string = "https://www.zenhotels.com/?sid=4bb7a1a4-e4bd-4bf4-a329-d07d05b8a85f"
  @Local viewModel: IndexViewModel = new IndexViewModel()
  @Param customUserAgent: string =
    'Mozilla/5.0 (Linux; Android 11; SF5_HW_S3 Build/RQ3A.211001.001; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/83.0.4103.120 Safari/537.36';
  @Param config: BaseWebConfig = new BaseWebConfig()

  // @Param scriptsStart: Array<ScriptItem> = [{ script: "", scriptRules: ["*"] }];
  // @Param scriptsEnd: Array<ScriptItem> = [{ script: "", scriptRules: ["*"] }];

  aboutToAppear() {
    this.config.init(this.url, new webview.WebviewController())
    this.config.getAttribute().width("100%").layoutWeight(1)
    this.config.setJSBridgeObj(this.webBridge)

    this.listener.addListener(() => {
      return this.onBackPress()
    })
  }

  build() {
    Column() {
      Text("zenhotels").height(50).fontWeight(FontWeight.Bold).fontSize(18)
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
          if (this.url === this.getController()?.getUrl()) {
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
}