import { LoginPrivacyAgreementComponent } from '../module/login/components/LoginPrivacyAgreementComponent'
import { FunctionalButton, functionalButtonComponentManager } from '@kit.ScenarioFusionKit'
import { promptAction } from '@kit.ArkUI'
import { CommonLoginViewModel } from '../module/login/viewModel/CommonLoginViewModel'
import { CommonLoginController } from '../module/login/controller/CommonLoginController'
import { HMLifecycleState, HMRouter, HMRouterMgr } from '@hadss/hmrouter'
import { PageConstant } from '../contants/PageContant'

@HMRouter({ pageUrl: PageConstant.LoginContainerPage })
@ComponentV2
export struct LoginContainerPage {
  @Consumer('dzvm') vm: CommonLoginViewModel = new CommonLoginViewModel()
  @Consumer('dzcontroller') controller: CommonLoginController = new CommonLoginController(this.vm)

  aboutToAppear(): void {
    HMRouterMgr.getCurrentLifecycleOwner()?.addObserver(HMLifecycleState.onBackPressed, () => {
      if (this.vm.showPrivacyModal) {
        this.vm.showPrivacyModal = !this.vm.showPrivacyModal
        return true
      } else {
        return false
      }

    })
  }

  build() {
    Column() {
      Column() {
        Image(this.vm.appInfo?.appIcon)
          .width(72)
          .aspectRatio(1)
          .margin({ bottom: 16 })

        Text(`欢迎使用${this.vm.appInfo?.appName}`)
          .fontColor("#1A1A1A")
          .fontWeight(FontWeight.Medium)
          .fontSize(24)
          .maxFontSize(24)
          .minFontSize(16)
          .maxLines(1)
          .lineHeight(24)
          .margin({ bottom: 16 })
          .fontFamily("HarmonyOS Sans SC-Medium")

        Column() {
        }
        .width("100%")
        .height(100)
        .backgroundColor(Color.Pink)
        .onClick(() => {
          try {
            HMRouterMgr.push({ pageUrl: "page/home" })
          } catch (e) {
            promptAction.showToast({ message: `跳转失败${e}` })
          }
        })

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
                  promptAction.showToast({
                    message: `请详细阅读《${this.vm.appInfo?.appName}隐私政策》`,
                    offset: { dx: 0, dy: 180 }
                  })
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
            Span(`《${this.vm.appInfo?.appName}隐私政策》`)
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
        privacyUrl: this.vm.appInfo?.privacyUrl,
        callback: () => {
          this.vm.showPrivacyModal = false
        }
      })
    }
  }
}
