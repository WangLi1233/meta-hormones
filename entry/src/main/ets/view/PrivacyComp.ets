import { Lifecycle } from '../utils/Lifecycle'
import { webview } from '@kit.ArkWeb'
import { BaseWebConfig } from 'commonweb'
import { WebBridge } from '../web/WebBridge'
import { NoFastClick, PromptActionClass, WindowUtils } from 'commonbase'
import { WebLayout } from './WebLayout'
import { WebScript } from '../WebScript'
import { PrivacyWebScript } from '../PrivacyWebScript'
import { CustomLoadIntercept, CustomLoadIntercept2 } from '../web/intercept/CustomLoadIntercept'
import { CustomRequestIntercept, CustomRequestIntercept2 } from '../web/intercept/CustomRequestIntercept'

@ComponentV2
export struct PrivacyComp {
  @Local listener: Lifecycle = new Lifecycle()
  @Local statusHeight: number = 0
  controller: webview.WebviewController = new webview.WebviewController()
  config: BaseWebConfig = new BaseWebConfig()
  webBridge: WebBridge = new WebBridge()
  @Require @Param url: string
  @Require @Param title: string

  aboutToAppear(): void {
    this.statusHeight = WindowUtils.getEntryWindow().getStatusHeight()
    this.config.init(this.url, this.controller)
    this.config.getAttribute().width("100%").layoutWeight(1)
    this.config.setJSBridgeObj(this.webBridge)

  }

  build() {
    Column() {
      this.WebTitle()
      WebLayout({
        listener: this.listener,
        webDebug: true,
        config: this.config,
        domEndScript:PrivacyWebScript.domEndScript,
        pageStartScript: PrivacyWebScript.pageStartScript,
        pageEndScript: PrivacyWebScript.pageEndScript,
        whiteScreenScript: PrivacyWebScript.whiteScreenScript,
        loadInterceptList: [new CustomLoadIntercept(), new CustomLoadIntercept2()],
        requestIntercept: [new CustomRequestIntercept(), new CustomRequestIntercept2()]
      }).width("100%").layoutWeight(1)
    }
    .padding({ top: px2vp(this.statusHeight) })
    .height('100%')
    .width('100%')
  }

  onBackPress(): boolean | void {
    return this.listener.onBackPress()
  }

  @Builder
  WebTitle() {
    RelativeContainer() {
      Image($r('app.media.icon_common_back'))
        .id("_back")
        .width(24)
        .height(24)
        .onClick(NoFastClick(() => {
          // this.controller.loadUrl(this.url)
          PromptActionClass.closeDialog()
        }))
        .responseRegion({
          x: '-50%',
          y: '-50%',
          width: '150%',
          height: '150%'
        })
        .alignRules({
          left: { anchor: "__container__", align: HorizontalAlign.Start },
          center: { anchor: "__container__", align: VerticalAlign.Center },
        })
        .margin({ left: 18 })

      Text(this.title)
        .id("title")
        .fontColor('#FF000000')
        .fontSize(20)
        .fontFamily('HarmonyOS Sans SC-Bold')
        .fontWeight(500)
        .alignRules({
          left: { anchor: "_back", align: HorizontalAlign.End },
          center: { anchor: "__container__", align: VerticalAlign.Center },
        })
    }.height(53)
  }
}