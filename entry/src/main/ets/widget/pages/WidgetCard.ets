@Entry
@Component
struct WidgetCard {
  /*
   * The title.
   */
  // readonly TITLE: string = 'Keeta';
  // readonly SUB_TITLE: string = '世界领先的食品配送服务';
  /*
   * The action type.
   */
  readonly ACTION_TYPE: string = 'router';
  /*
   * The ability name.
   */
  readonly ABILITY_NAME: string = 'EntryAbility';
  /*
   * The message.
   */
  readonly MESSAGE: string = 'add detail';
  /*
   * The width percentage setting.
   */
  readonly FULL_WIDTH_PERCENT: string = '100%';
  /*
   * The height percentage setting.
   */
  readonly FULL_HEIGHT_PERCENT: string = '100%';

  // 新增背景图片URL
  readonly BACKGROUND_IMAGE: Resource = $r('app.media.newBigBack'); // 或者使用网络图片URL

  build() {
    // 使用Stack布局来实现背景图片
    Stack() {
      // 背景图片
      Image(this.BACKGROUND_IMAGE)
        .width(this.FULL_WIDTH_PERCENT)
        .height(this.FULL_HEIGHT_PERCENT)
        .objectFit(ImageFit.Cover) // 确保图片覆盖整个区域
        .opacity(0.8) // 可以调整透明度让内容更清晰

      // 内容区域
      // Row({space: 6}) {
      //   Image($r("app.media.app_icon"))
      //     .width(32)
      //     .aspectRatio(1)
      //     .margin({right: 0})

        // Column({space: 4}) {
        //   Text(this.TITLE)
        //     .fontSize($r('app.float.font_size'))
        //     .fontWeight(FontWeight.Medium)
        //     .fontColor($r('app.color.item_title_font'))
        //     .maxLines(2)
        //
        //   Text(this.SUB_TITLE)
        //     .fontSize(6)
        //     .lineHeight(12)
        //     .fontColor(Color.White) // 修改文字颜色以便在背景上更清晰
        //     .fontWeight(FontWeight.Regular)
        //     .minFontSize(1)
        //     .maxLines(1)
        // }
      //   .layoutWeight(1) // 让Column占据剩余空间
      // }
      // .padding({left: 15, right: 20})
      // .width(this.FULL_WIDTH_PERCENT)
      // .height(this.FULL_HEIGHT_PERCENT)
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