import { hilog } from '@kit.PerformanceAnalysisKit';
import { commonEventManager } from '@kit.BasicServicesKit';
import { privacyManager } from '@kit.StoreKit';
import { LogUtil } from '../utils/LogUtil';

const TAG = 'PrivacySubscribe';


/**
 * @des 隐私协议订阅
 * @author SQD
 * @date 2025/8/18
 */

@ObservedV2
class PrivacySubscribeUtil {
  //隐私协议签署成功的回调
  public privacyResultCallback: (() => void) | undefined = undefined;
  //隐私协议签署失败的回调
  public privacyFailedCallback: (() => void) | undefined = undefined;
  // 模糊状态
  @Trace BlurStyle = BlurStyle.Thin
  private readonly eventId = 'usual.event.PRIVACY_STATE_CHANGED';
  // 订阅者信息, 用于保存创建成功的订阅者对象，后续使用其完成订阅及退订的动作
  private subscriber: commonEventManager.CommonEventSubscriber | undefined = undefined;
  // 事件列表
  private subscribeInfo: commonEventManager.CommonEventSubscribeInfo = {
    events: [this.eventId]
  };
  private privacyAgreeEventSubscriber?: commonEventManager.CommonEventSubscriber

  /*
   * 公共事件订阅
   * */
  public subscribe(): void {
    this.privacyAgreeEventSubscriber = commonEventManager.createSubscriberSync(this.subscribeInfo)
    hilog.info(0, TAG, 'subscribe');
    // 创建订阅者
    commonEventManager.createSubscriber(this.subscribeInfo).then((commonEventSubscriber) => {

      this.subscriber = commonEventSubscriber;
      hilog.info(0, TAG, 'createSubscriber', JSON.stringify(commonEventSubscriber));
      // 订阅公共事件
      try {
        commonEventManager.subscribe(this.subscriber, (err, data) => {
          // 当公共事件订阅成功后，事件触发时执行的回调函数
          if (err) {
            hilog.error(0, TAG, `subscribe failed, code is ${err?.code}, message is ${err?.message}`);
            return;
          }
          let result = JSON.parse(data?.data ?? '{}')?.resultType as number;
          hilog.info(0, TAG, ` result is ${JSON.stringify(data)},`);
          if (result === 1) {
            // 隐私同意处理
            this.BlurStyle = BlurStyle.NONE
            hilog.info(0, TAG, `  this.BlurStyleis ${JSON.stringify(this.BlurStyle)},`);
            this.privacyResultCallback?.()
          } else {
            this.BlurStyle = BlurStyle.Thin
            this.privacyFailedCallback?.()
            LogUtil.i(TAG, '隐私协议未签署')
          }
        });
      } catch (error) {
        hilog.error(0, TAG,
          'init createSubscriber failed, exception code: ' + error.code + ', exception message: ' + error.message);
      }
    });
  }

  /*
   * 取消公共事件订阅
   * */
  public unSetup() {
    try {
      LogUtil.i(TAG, '隐私协议未签署')
      commonEventManager.unsubscribe(this.privacyAgreeEventSubscriber)
    } catch (e) {
      LogUtil.e(TAG, '取消订阅失败， 有可能没有时机产生订阅')
    }
  }

  /**
   * @des 获取隐私协议签署状态
   * @author SQD
   * @date 2025/8/18
   */

  getPrivacyResults() {
    try {
      // 隐私签署结果类型有三个：0-->不同意隐私协议; 1-->同意完整模式; 2-->协议发生变更，需要重新签署协议
      let appPrivacyResults: privacyManager.AppPrivacyResult[] = privacyManager.getAppPrivacyResult();
      if (appPrivacyResults.length > 0 && appPrivacyResults[0].result === 1) {
        // 同意签署关闭
        this.BlurStyle = BlurStyle.NONE
      } else {
        this.BlurStyle = BlurStyle.Thin
      }
    } catch (error) {
      console.error('TAG',
        'GetAppPrivacyResultPublic exception code: ' + error.code + ', exception message: ' + error.message);
    }
  }

  /**
   * @des 设置隐私协议签署成功的回调
   * @author SQD
   * @date 2025/8/18
   */
  public setPrivacyResultCallback(callback: Callback<void>): void {
    this.privacyResultCallback = callback
  }

  /**
   * @des 设置隐私协议签署失败的回调
   * @author SQD
   * @date 2025/8/18
   */
  public setPrivacyFailedCallback(callback: () => void): void {
    this.privacyFailedCallback = callback
  }
}

export const privacySubscribeUtil = new PrivacySubscribeUtil();

/**
 * @des 配合 使用隐私协议背景蒙层
 * @author SQD
 * @date 2025/8/18
 */

/*
   .foregroundBlurStyle(privacySubscribeUtil.BlurStyle,
    { colorMode: ThemeColorMode.LIGHT, adaptiveColor: AdaptiveColor.DEFAULT, scale: 1.0 })
*/


/**
 * @des 本地隐私协议配置文件
 * @author SQD
 * @date 2025/8/18
 */

/*{
  'module': {
  'name': 'entry',
  'type': 'entry',
  'description': '$string:module_desc',
  'metadata': [
  {
    'name': 'appgallery_privacy_hosted',
  // 是否启用隐私弹框，1表示启用，其他值均表示不启用
  'value': '1'
  },
  {
    'name': 'appgallery_privacy_link_privacy_statement',
  // 隐私协议url（https），在隐私弹框中作为隐私协议的内容
  'value': 'https://www.example.com/'
    // 必须是https网址
  },
  {
    'name': 'appgallery_privacy_link_user_agreement',
  // 用户协议url（https），在隐私弹框中作为用户协议的内容
  'value': 'https://www.example.com/'
    // 必须是https网址
  },
  {
    'name': 'appgallery_privacy_link_user_agreements',
  // 注意使用时单个和多个
  'value': 'link_user_agreements.json'
    // 配置json文件名称，示例配置见下文
  }
  ]
  // ...
}
}*/

/*{
  'user_agreement_Infos': [
  {
    'name': '用户协议1',
  // 需要展示的用户协议名字1
  'url': 'https://xxxx'
    // 用户协议链接地址
  },
  {
    'name': '用户协议2',
  // 需要展示的用户协议名字2
  'url': 'https://xxxx'
    // 用户协议链接地址
  }
  ]
}*/
