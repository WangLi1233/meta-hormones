import { HMRouterMgr } from '@hadss/hmrouter';
import { common } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { LogUtil } from '../utils/LogUtil';
import { ScreenUtil } from '../utils/ScreenUtil';

/**
 * @des 描述
 * @author ZhangYiChi
 * @date 2025/3/5
 */
let TAG = 'AtomicDz'

export class AtomicDz {
  static config: AtomicSDKConfig

  static onCreate(content: common.UIAbilityContext, config: AtomicSDKConfig = new AtomicSDKConfig()) {
    AtomicDz.config = config
    if (config.initHM) {
      HMRouterMgr.openLog('DEBUG')
      HMRouterMgr.init({
        context: content
      })
      LogUtil.i(TAG, 'AtomicDz onCreate')
    }
    ScreenUtil.init(content)
  }



}

export class AtomicSDKConfig {
  initHM: boolean = true
}
