import { NoFastClick, WindowUtils } from 'commonbase';
import { Lifecycle } from '../utils/Lifecycle';
import { WebLayout } from '../view/WebLayout';
import { webview } from '@kit.ArkWeb';
import { BaseWebConfig } from 'commonweb';
import { WebBridge } from '../web/WebBridge';
import { AppConfig } from '../AppConfig';
import { WebScript } from '../WebScript';
import { CustomRequestIntercept, CustomRequestIntercept2 } from '../web/intercept/CustomRequestIntercept';
import { CustomLoadIntercept, CustomLoadIntercept2 } from '../web/intercept/CustomLoadIntercept';

@Entry
@ComponentV2
struct Index {
  @Local listener: Lifecycle = new Lifecycle()
  @Local statusHeight: number = 0
  controller: webview.WebviewController = new webview.WebviewController()
  config: BaseWebConfig = new BaseWebConfig()
  webBridge: WebBridge = new WebBridge()
  url: string | Resource = AppConfig.webUrl

  aboutToAppear(): void {
    this.statusHeight = WindowUtils.getEntryWindow().getStatusHeight()
    this.config.init(this.url, this.controller)
    this.config.getAttribute().width("100%").layoutWeight(1)
    this.config.setJSBridgeObj(this.webBridge)

    AlertDialog.show(
      {
        title: '提醒',
        message: '目前仅在非大陆地区（包含港澳台地区）提供服务器，请确认后使用',
        autoCancel: true,
        alignment: DialogAlignment.Bottom,
        gridCount: 4,
        offset: { dx: 0, dy: -20 },
        primaryButton: {
          value: '确认',
          action: () => {

          }
        },
        // secondaryButton: {
        //   enabled: true,
        //   defaultFocus: true,
        //   style: DialogButtonStyle.HIGHLIGHT,
        //   value: 'ok',
        //   action: () => {
        //     console.info('Callback when the second button is clicked');
        //   }
        // },
        // cancel: () => {
        //   console.info('Closed callbacks');
        // },
        onWillDismiss: (dismissDialogAction: DismissDialogAction) => {
          console.info("reason=" + JSON.stringify(dismissDialogAction.reason))
          console.log("dialog onWillDismiss")
          if (dismissDialogAction.reason === DismissReason.PRESS_BACK) {
            dismissDialogAction.dismiss();
          }
          if (dismissDialogAction.reason === DismissReason.TOUCH_OUTSIDE) {
            dismissDialogAction.dismiss();
          }
        }
      }
    )
  }

  build() {
    Column() {
      this.WebTitle()
      WebLayout({
        listener: this.listener,
        webDebug: true,
        config: this.config,
        domStartScript: WebScript.domStartScript,
        domEndScript: WebScript.domEndScript,
        pageStartScript: WebScript.pageStartScript,
        pageEndScript: WebScript.pageEndScript,
        whiteScreenScript: WebScript.whiteScreenScript,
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
      Image($r('app.media.icon_app_web_home'))
        .id("home")
        .width(20)
        .height(20)
        .onClick(NoFastClick(() => {
          this.controller.loadUrl(this.url)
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
      Image($r('app.media.icon_app_web_refresh'))
        .id("refresh")
        .width(20)
        .height(20)
        .onClick(NoFastClick(() => {
          this.controller.refresh()
        }))
        .margin({ left: 18 })
        .responseRegion({
          x: '-50%',
          y: '-50%',
          width: '150%',
          height: '150%'
        })
        .alignRules({
          left: { anchor: "home", align: HorizontalAlign.End },
          center: { anchor: "__container__", align: VerticalAlign.Center },
        })
      Text("Visit Dubai - Official Guide")
        .id("title")
        .fontColor('#FF000000')
        .fontSize(14)
        .fontFamily('HarmonyOS Sans SC-Bold')
        .fontWeight(500)
        .alignRules({
          middle: { anchor: "__container__", align: HorizontalAlign.Center },
          center: { anchor: "__container__", align: VerticalAlign.Center },
        })
    }.height(53)
  }
}