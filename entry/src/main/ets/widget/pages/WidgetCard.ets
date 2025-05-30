@Entry
@Component
struct WidgetCard {
  /*
   * The title.
   */
  readonly TITLE: string = 'Visit Dubai -\n Official Guide';
  readonly SUB_TITLE: string = '欢迎探索迪拜无限可能';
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

  build() {
    Row({space: 6}) {
      Image($r("app.media.icon")).width(32).aspectRatio(1).margin({ right:0 })
      Column({space: 4}) {
        Text(this.TITLE)
          .fontSize($r('app.float.font_size'))
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.item_title_font'))
          .maxLines(2)
        Text(this.SUB_TITLE)
          .fontSize(9)
          .lineHeight(12)
          .fontColor('rgba(0, 0, 0, 0.5)')
          .fontWeight(FontWeight.Regular)
          .minFontSize(1)
          .maxLines(1)
      }
    }
    .padding({ left: 15, right: 20 })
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