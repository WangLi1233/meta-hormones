import { AttributeUpdater } from '@kit.ArkUI';
import { HMDefaultGlobalAnimator, HMNavigation } from '@hadss/hmrouter';
import BuildProfile from 'BuildProfile';

export let MAIN_NAVIGATION_ID: string = 'MainNavigationId'

@Entry
@Component
struct MainPage {
  modifier: HomeNavModifier = new HomeNavModifier();

  build() {
    // @Entry中需要再套一层容器组件,Column或者Stack
    Stack() {
      // 使用HMNavigation容器
      HMNavigation({
        navigationId: MAIN_NAVIGATION_ID,
        homePageUrl: "page://PlaceholderPage",
        options: {
          standardAnimator: HMDefaultGlobalAnimator.STANDARD_ANIMATOR,
          dialogAnimator: HMDefaultGlobalAnimator.DIALOG_ANIMATOR,
          modifier: this.modifier
        }
      })


      /*      AppNotifyComponent()
              .hitTestBehavior(HitTestMode.None)
              .margin(horizontal(16))

            CheckNotifyWebComponent()*/
    }
    .alignContent(Alignment.Top)
    .width('100%')
    .height('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }

  /**
   * Sample code for using HUAWEI ID to log in to atomic service.
   * According to the Atomic Service Review Guide, when a atomic service has an account system,
   * the option to log in with a HUAWEI ID must be provided.
   * The following presets the atomic service to use the HUAWEI ID silent login function.
   * To enable the atomic service to log in successfully using the HUAWEI ID, please refer
   * to the HarmonyOS HUAWEI ID Access Guide to configure the client ID and fingerprint certificate.
   */

}

class HomeNavModifier extends AttributeUpdater<NavigationAttribute> {
  initializeModifier(instance: NavigationAttribute): void {
    instance.mode(NavigationMode.Stack);
    instance.navBarWidth('100%');
    instance.hideTitleBar(true);
    instance.hideToolBar(true);
  }
}