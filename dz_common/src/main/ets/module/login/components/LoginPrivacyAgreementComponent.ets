import { webview } from '@kit.ArkWeb';
import { ScreenUtil } from '../../../utils/ScreenUtil';
import { CommonTitleBar } from './CommonTitleBar';
import { promptAction } from '@kit.ArkUI';

@ComponentV2
export struct LoginPrivacyAgreementComponent {
  controller: webview.WebviewController = new webview.WebviewController();
  @Require @Param callback?: () => void
  @Require @Param privacyUrl: string

  aboutToAppear(): void {
    promptAction.showToast({ message: ScreenUtil.getNavIndicatorHeight().toString() })
  }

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
      .padding({ top: ScreenUtil.getNavIndicatorHeight() })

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
