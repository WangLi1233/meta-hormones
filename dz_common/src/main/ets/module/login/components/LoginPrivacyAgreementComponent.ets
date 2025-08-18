import { webview } from '@kit.ArkWeb';
import { CommonTitleBar } from './CommonTitleBar';

@ComponentV2
export struct LoginPrivacyAgreementComponent {
  controller: webview.WebviewController = new webview.WebviewController();
  @Require @Param callback?: () => void
  @Require @Param privacyUrl: string

  build() {
    Column() {
      Column() {
        CommonTitleBar({
          title: "隐私政策",
          onHomeClick: () => {
            this.callback?.()
          },
          showArrowLeft: true,
          showRefreshEntrance: false
        })
      }
      .padding({ top: 48 })

      Web({
        src: this.privacyUrl,
        controller: this.controller,
      })
        .cacheMode(CacheMode.None)
        .width('100%')
        .layoutWeight(1)
        .geolocationAccess(true)//设置是否开启获取地理位置权限，默认开启。
        .onlineImageAccess(true)
        .javaScriptAccess(true)
        .domStorageAccess(true)
        .databaseAccess(true)
        .mixedMode(MixedMode.All)
        .darkMode(WebDarkMode.Auto)
        .height("100%")
        .width('100%')
    }
    .width('100%')
    .height("100%")
  }
}
