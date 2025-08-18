import { LoginPrivacyAgreementComponent } from './LoginPrivacyAgreementComponent'
import { FunctionalButton, functionalButtonComponentManager } from '@kit.ScenarioFusionKit'
import { promptAction } from '@kit.ArkUI'
import { CommonLoginViewModel } from '../viewModel/CommonLoginViewModel'
import { CommonLoginController } from '../controller/CommonLoginController'
import { AtomicLoginHelper } from '../../../helper/AtomicLoginHelper'

@ComponentV2
export struct CommonLoginComponent {
  @Local vm: CommonLoginViewModel = new CommonLoginViewModel()
  controller: CommonLoginController = new CommonLoginController(this.vm)
  @Event onInitHelper: () => AtomicLoginHelper
  @Param @Require appName: string
  @Param @Require appIcon: ResourceStr
  //隐私协议Url
  @Param @Require privacyUrl: string

  aboutToAppear(): void {
    this.controller.setAtomicHelper(this.onInitHelper())
  }

  build() {
    Column() {
      Column() {
        Image(this.appIcon)
          .width(72)
          .aspectRatio(1)
          .margin({ bottom: 16 })

        Text(`欢迎使用${this.appName}`)
          .fontColor("#1A1A1A")
          .fontWeight(FontWeight.Medium)
          .fontSize(24)
          .maxFontSize(24)
          .minFontSize(16)
          .maxLines(1)
          .lineHeight(24)
          .margin({ bottom: 16 })
          .fontFamily("HarmonyOS Sans SC-Medium")

        FunctionalButton({
          params: {
            // OpenType.GET_PHONE_NUMBER表示Button为快速验证手机号类型
            openType: functionalButtonComponentManager.OpenType.GET_PHONE_NUMBER,
            label: '手机号一键授权',
            // 调整Button样式
            styleOption: {
              styleConfig: new functionalButtonComponentManager.ButtonConfig()
                .fontSize(16)
                .fontColor("#1A1A1A")
                .size({ width: "100%" })
                .backgroundColor('#F3EC19')
                .padding({ top: 10, bottom: 10 }),
              hoverClass: functionalButtonComponentManager.HoverClassType.HOVER_CLASS
            },
          },
          // OpenType为“GET_PHONE_NUMBER”时，回调必须选择“onGetPhoneNumber”
          controller: new functionalButtonComponentManager.FunctionalButtonController()
            .onGetPhoneNumber((err, data) => {
              if (err) {
                this.controller.rejectAuthorization(err)
              } else {
                if (this.vm.isAgree) {
                  this.controller.agreeAuthorization(data)
                } else {
                  promptAction.showToast({ message: `请详细阅读《${this.appName}隐私政策》`, offset: { dx: 0, dy: 180 } })
                }
              }
            })

        }).clickEffect({ scale: 0.8, level: ClickEffectLevel.LIGHT })
          .margin({ bottom: 19 })

        Row() {
          Checkbox()
            .select(this.vm.isAgree)
            .selectedColor('#6597FF')
            .width(16)
            .aspectRatio(1)
            .onChange((value: boolean) => {
              this.vm.isAgree = value
            })
          Text() {
            Span('已阅读并同意')
              .fontColor('#676767')
            Span(`《${this.appName}隐私政策》`)
              .fontColor('#4471FF')
              .onClick(() => {
                this.vm.showPrivacyModal = true
              })
          }
          .fontSize(12)
          .lineHeight(14)
        }
      }
    }
    .bindContentCover($$this.vm.showPrivacyModal, this.privacyModal(), {
      backgroundColor: Color.White,
    })
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .padding({
      left: 24,
      right: 24,
      top: 32,
      bottom: 32
    })
  }

  /*
   * 隐私政策全模态
   * */
  @Builder
  privacyModal() {
    Column() {
      LoginPrivacyAgreementComponent({
        privacyUrl: this.privacyUrl,
        callback: () => {
          this.vm.showPrivacyModal = false
        }
      })
    }
  }
}
