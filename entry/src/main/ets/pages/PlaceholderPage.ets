import { AttributeUpdater } from "@kit.ArkUI";
import { HMDefaultGlobalAnimator, HMNavigation, IHMAnimator } from '@hadss/hmrouter';
import { HMLifecycleState, HMPopInfo, HMRouter, HMRouterMgr } from '@hadss/hmrouter';
import BuildProfile from 'BuildProfile';

/**
 * @des 描述
 * @author ZhangYiChi
 * @date 2025/11/7 20:22
 */
let TAG = "PlaceholderPage"
@HMRouter({
  pageUrl: "page://PlaceholderPage",
  singleton: true,
})
@ComponentV2
export struct PlaceholderPage {
  modifier: PlaceholderNavModifier = new PlaceholderNavModifier();

  build() {
    // @Entry中需要再套一层容器组件,Column或者Stack
    Column() {
      // 使用HMNavigation容器
      HMNavigation({
        navigationId: "MainNavigationId11",
        homePageUrl:  BuildProfile.entrance,
        options: {
          standardAnimator:standardAnim ,
          dialogAnimator: dialogAnim,
          modifier: this.modifier
        }
      })
        .onAppear(() => {
        })
    }
    .backgroundColor(Color.Pink)
    .size({ width: '100%', height: '100%' })
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }

  aboutToAppear() {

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

class PlaceholderNavModifier extends AttributeUpdater<NavigationAttribute> {
  initializeModifier(instance: NavigationAttribute): void {
    instance.mode(NavigationMode.Stack);
    instance.navBarWidth('100%');
    instance.hideTitleBar(true);
    instance.hideToolBar(true);
  }
}

//standard 系统默认
export const standardAnim: IHMAnimator.Effect = HMDefaultGlobalAnimator.STANDARD_ANIMATOR

//dialog 系统默认
export const dialogAnim: IHMAnimator.Effect = HMDefaultGlobalAnimator.DIALOG_ANIMATOR
