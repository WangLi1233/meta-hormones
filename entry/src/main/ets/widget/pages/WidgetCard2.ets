@Entry
@Component
struct WidgetCard2 {
  readonly TITLE: string = 'Keeta';
  readonly ACTION_TYPE: string = 'router';
  readonly ABILITY_NAME: string = 'EntryAbility';
  readonly MESSAGE: string = 'add detail';
  readonly FULL_WIDTH_PERCENT: string = '100%';
  readonly FULL_HEIGHT_PERCENT: string = '100%';
  readonly BACKGROUND_IMAGE: Resource = $r('app.media.backSmallCard');

  build() {
    Stack() {
      // 背景图片（保持原有样式）
      Image(this.BACKGROUND_IMAGE)
        .width(this.FULL_WIDTH_PERCENT)
        .height(this.FULL_HEIGHT_PERCENT)
        .objectFit(ImageFit.Cover)
        .opacity(0.8)

      // 优化后的内容区域
      // Row() {
      //   // 左侧文本区域（添加权重优先布局）
      //   Column() {
      //     Text(this.TITLE)
      //       .fontSize($r('app.float.font_size'))
      //       .fontWeight(FontWeight.Medium)
      //       .fontColor($r('app.color.item_title_font'))
      //       .maxLines(2)
      //       .textAlign(TextAlign.Start) // 左对齐
      //   }
      //   .layoutWeight(1) // 让文本区域占据剩余空间
      //   .margin({ left: 15 })
      //
      //   // 右侧图标（固定宽度）
      //   Image($r("app.media.app_icon"))
      //     .width(32)
      //     .height(32)
      //     .margin({ right: 20 })
      // }
      // .width(this.FULL_WIDTH_PERCENT)
      // .height(this.FULL_HEIGHT_PERCENT)
      // .justifyContent(FlexAlign.SpaceBetween) // 左右两端对齐
    }
    .width(this.FULL_WIDTH_PERCENT)
    .height(this.FULL_HEIGHT_PERCENT)
    .onClick(() => {
      postCardAction(this, {
        action: this.ACTION_TYPE,
        abilityName: this.ABILITY_NAME,
        params: {
          message: this.MESSAGE
        }
      });
    })
  }
}