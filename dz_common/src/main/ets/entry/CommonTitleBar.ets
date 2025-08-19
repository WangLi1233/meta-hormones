/**
 * @des 描述
 * @author ZhangYiChi
 * @date 2025/2/27 14:51
 */
import { AppUtil } from '../utils/AppUtil'

@ComponentV2
export struct CommonTitleBar {
  @Event onHomeClick: () => void
  @Event onRefreshClick: () => void
  @Require @Param title: string
  @Param showArrowLeft: boolean = false
  @Param showRefreshEntrance: boolean = true

  build() {
    Column() {
      RelativeContainer() {
        Image(this.showArrowLeft ? $r('app.media.icon_common_back') : $r('app.media.icon_app_web_home'))
          .id("home")
          .width(20)
          .height(20)
          .onClick(() => {
            this.onHomeClick?.()
          })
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

        if (this.showRefreshEntrance) {
          Image($r('app.media.icon_app_web_refresh'))
            .id("refresh")
            .width(20)
            .height(20)
            .onClick(() => {
              this.onRefreshClick?.()
            })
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
        }

        Text(this.title)
          .id("title")
          .fontColor('#FF000000')
          .fontSize(14)
          .fontFamily('HarmonyOS Sans SC-Bold')
          .fontWeight(500)
          .width("50%")
          .maxLines(1)
          .textAlign(TextAlign.Center)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .alignRules({
            middle: { anchor: "__container__", align: HorizontalAlign.Center },
            center: { anchor: "__container__", align: VerticalAlign.Center },
          })
      }.height(53).width("100%")
    }
    .padding({ top: AppUtil.getStatusBarHeight() })

  }
}