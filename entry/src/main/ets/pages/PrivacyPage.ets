import { PromptActionClass, SPUtils } from 'commonbase'
import { SPKey } from '../constant/Constant'
import { ComponentContent, router } from '@kit.ArkUI'
import { PrivacyComp } from '../view/PrivacyComp'
import { common } from '@kit.AbilityKit'

class PrivacyTextModel {
  url: string = ""
  title: string = ""

  constructor(url: string, title: string) {
    this.url = url
    this.title = title
  }
}


@Builder
function PrivacyTextBuilder(param: PrivacyTextModel) {
  PrivacyComp({
    url: param.url,
    title: param.title
  })
}

@Entry
@ComponentV2
struct PrivacyPage {
  @Local url: string = ""
  private ctx: UIContext = this.getUIContext();

  aboutToAppear(): void {
    PromptActionClass.setContext(this.ctx);
    PromptActionClass.setOptions({ alignment: DialogAlignment.Center });
  }

  agree() {
    SPUtils.putBoolean(SPKey.privacyAuthInfo, true)
    router.replaceUrl({ url: "pages/Index" })
  }

  build() {
    Stack() {

      Column({ space: 8 }) {
        Text('用户协议及隐私保护')
          .fontSize(20)
          .fontColor('#1A1A1A')
          .lineHeight(24)
          .fontWeight(FontWeight.Medium)
          .fontFamily('HarmonyOS Sans SC-Medium')
        Text() {
          Span('欢迎使用Visit Dubai - Official Guide，我们非常重视您的个人信息和隐私保护，在您使用“Visit Dubai - Official Guide”之前，请您仔细阅读')
          Span('《隐私政策》')
            .fontColor('rgba(0, 109, 242, 1)')
            .onClick((event) => {
              let contentNode: ComponentContent<Object> =
                new ComponentContent(this.ctx, wrapBuilder(PrivacyTextBuilder),
                  new PrivacyTextModel("https://www.visitdubai.com/zh/privacy-notice", "隐私政策"));
              PromptActionClass.openDialog(contentNode)
            })
          Span('和')
          Span('《用户协议》')
            .fontColor('rgba(0, 109, 242, 1)')
            .onClick((event) => {
              let contentNode: ComponentContent<Object> =
                new ComponentContent(this.ctx, wrapBuilder(PrivacyTextBuilder),
                  new PrivacyTextModel("https://www.visitdubai.com/zh/terms-of-use", "用户协议"));
              PromptActionClass.openDialog(contentNode)
            })
          Span('，我们将严格按照您同意的各项条款使用您的个人信息，以便为您提供更好的服务。')
        }
        .lineHeight(18)
        .fontWeight(FontWeight.Regular)
        .fontFamily('HarmonyOS Sans SC-Regular')
        .fontColor('#3D3D3D')
        .fontSize(12)

        Row() {
          Text('取消')
            .fontSize(16)
            .lineHeight(20)
            .fontWeight(FontWeight.Regular)
            .fontColor('rgba(1, 0, 30, 0.5)')
            .onClick((event) => {
              (getContext(this) as common.UIAbilityContext).terminateSelf()
            })
            .margin({ left: 20 })
            .height(30)
            .width(60)
            .textAlign(TextAlign.Center)

          Divider()
            .vertical(true)
            .height(30)
          Text('同意')
            .fontSize(16)
            .lineHeight(20)
            .fontWeight(FontWeight.Regular)
            .fontColor('rgba(0, 109, 242, 1)')
            .onClick((event) => {
              this.agree()
            })
            .margin({ right: 20 })
            .height(30)
            .width(60)
            .textAlign(TextAlign.Center)

        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceAround)

      }
      .width("95%")
      .justifyContent(FlexAlign.Center)
      .backgroundColor("#f1f3f5")
      .borderRadius(30)
      .padding(20)
    }
    .size({ width: '100%', height: '100%' })
    .backgroundColor("#f6f5f8")
    .backgroundBlurStyle(BlurStyle.Thick,
      { colorMode: ThemeColorMode.LIGHT, adaptiveColor: AdaptiveColor.DEFAULT, scale: 1.0 })
  }
}