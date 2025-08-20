import { HMDefaultGlobalAnimator, HMNavigation } from '@hadss/hmrouter';
import { AttributeUpdater } from '@kit.ArkUI';
import { PageConstant } from '../contants/PageContant';
import { AtomicLoginHelper } from '../helper/AtomicLoginHelper';
import { CommonLoginController } from '../module/login/controller/CommonLoginController';
import { CommonLoginViewModel } from '../module/login/viewModel/CommonLoginViewModel';

@ComponentV2
export struct CommonLoginComponent {
  @Local navId: string = "MainNavigationId22"
  @Param modifier: NavModifier = new NavModifier();
  @Provider('dzvm') vm: CommonLoginViewModel = new CommonLoginViewModel()
  @Provider('dzcontroller') controller: CommonLoginController = new CommonLoginController(this.vm)
  @Event onInitHelper: () => AtomicLoginHelper
  @Param @Require appName: string
  @Param @Require appIcon: ResourceStr
  //隐私协议Url
  @Param @Require privacyUrl: string

  aboutToAppear(): void {
    this.controller.setAtomicHelper(this.onInitHelper())
      .setAppInfo({
        appName: this.appName,
        appIcon: this.appIcon, privacyUrl: this.privacyUrl
      })
  }

  build() {

    Stack() {
      if (this.appName && this.appIcon && this.privacyUrl) {
        HMNavigation({
          navigationId: this.navId,
          homePageUrl: PageConstant.LoginContainerPage,
          options: {
            standardAnimator: HMDefaultGlobalAnimator.STANDARD_ANIMATOR,
            dialogAnimator: HMDefaultGlobalAnimator.DIALOG_ANIMATOR,
            modifier: this.modifier
          }
        })
      }
    }
    .width("100%")
    .height("100%")
  }
}

class NavModifier extends AttributeUpdater<NavigationAttribute> {
  initializeModifier(instance: NavigationAttribute): void {
    instance.hideNavBar(true);
  }
}
