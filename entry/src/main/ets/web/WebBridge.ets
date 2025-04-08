import { BaseJSBridgeObject } from 'commonweb/src/main/ets/common/web/base/BaseJSBridgeObject';
import { webview } from '@kit.ArkWeb';
import { Logger } from 'commonbase/src/main/ets/common/utils/Logger';
import { WebBridgeType } from './listener/WebBridgeListener';
import { bundleManager, common } from '@kit.AbilityKit'
import { call } from '@kit.TelephonyKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { JSMethodData } from 'commonweb';
import { paymentService } from '@kit.PaymentKit';
import { Toast } from 'commonbase';
import { JSBridgeCallback } from 'commonweb/src/main/ets/common/web/callback/JSBridgeCallback';

const TAG = "jsBridge"

export class WebBridge extends BaseJSBridgeObject {
  controller?: webview.WebviewController

  constructor(controller?: webview.WebviewController) {
    super()
    this.controller = controller

    this.addMethod("getCookie", (data: JSMethodData, callback) => {
      if (data && typeof data === 'object') {
        const url = data["url"] as string
        const incognito = data["incognito"] as boolean
        let value = webview.WebCookieManager.fetchCookieSync(url, incognito);
        const result: JSMethodData = {
          "data": value
        }
        return callback.onSuccess(result)
      }

    })

    this.addMethod("setCookie", (data: JSMethodData, callback) => {
      if (data && typeof data === 'object') {
        const url = data["url"] as string
        const value = data["value"] as string
        const incognito = data["incognito"] as boolean
        webview.WebCookieManager.configCookieSync(url, value, incognito);
        callback.onSuccess({})
      }
    })

    this.addMethod("showNetworkError", (data: JSMethodData, callback) => {
      this.listener?.callback(WebBridgeType.showNetwork, "")
      return callback.onSuccess({})
    })
    // 拉起发送邮箱功能
    this.addMethod("jsBridgeEmail", (data: JSMethodData, callback) => {
      if (data && typeof data === 'object') {
        const url = data["url"] as string
        let ctx = getContext(this) as common.UIAbilityContext;
        ctx.startAbility({
          action: 'ohos.want.action.sendToData',
          uri: url
        })
        return callback.onSuccess({})
      }
    })
    // 拉起发送邮箱功能
    this.addMethod("jsBridgeCallMake", (data: JSMethodData, callback) => {
      if (data && typeof data === 'object') {
        const url = data["url"] as string
        call.makeCall(url, (err: BusinessError) => {
          if (!err) {
            console.log("make call success.");
          } else {
            console.log("make call fail, err is:" + JSON.stringify(err));
          }
        });
        return callback.onSuccess({})
      }
    })

    this.addMethod("requestPayment", (data: JSMethodData, callback) => {
      if (typeof data === 'string' && data) {
          this.requestPayment(data,callback)
      }
    })

    this.addMethod("cashierPicker", (data: JSMethodData, callback) => {
      if (typeof data === 'object' && data) {
        this.cashierPicker(data as paymentService.PaymentInfo,callback)
      }
    })
  }

  public log(...data: Object[]): void {
    Logger.info(TAG, ...data)
  }


  async cashierPicker(paymentInfo: paymentService.PaymentInfo,
    callback: JSBridgeCallback){
    let context = getContext(this) as common.UIAbilityContext;
    if(paymentInfo.extraInfo && JSON.parse(paymentInfo.extraInfo).selectedPaymentType === "wechat_pay"){
      if (!isWechatAppExist()) {
        Toast.show('暂未安装微信，请先去华为应用市场安装')
        callback.onFail({ code: 9630, message: '未安装微信' } as BusinessError)
        return
      }
    }
    if(paymentInfo.extraInfo && JSON.parse(paymentInfo.extraInfo).selectedPaymentType === "ali_pay"){
      if (!isAlipayAppExist()) {
        Toast.show('暂未安装支付宝，请先去华为应用市场安装')
        callback.onFail({ code: 9630, message: '未安装支付宝' } as BusinessError)
        return
      }
    }


    Logger.info('pay_log cashierPicker judgeIsInstallAlipay的参数：', isAlipayAppExist());
    Logger.info('pay_log cashierPicker 开始执行，接受到的参数：', JSON.stringify(paymentInfo));
    let paymentResult: paymentService.PickerResult | BusinessError = {}
    try {
      paymentResult = await paymentService.cashierPicker(context, paymentInfo) // 正式调用
      // paymentResult = await testPromise() // 测试调用
      Logger.info('pay_log cashierPicker succeed：', JSON.stringify(paymentResult));
    } catch (error) {
      paymentResult = error
      Logger.info('pay_log cashierPicker error', JSON.stringify(error));
      callback.onFail(paymentResult)
    }
    Logger.info('pay_log cashierPicker End', JSON.stringify(paymentResult));
    callback.onSuccess(paymentResult)
  }

  async requestPayment(orderStr: string, callback: JSBridgeCallback) {
    let context = getContext(this) as common.UIAbilityContext;
    Logger.info('pay_log requestPayment Start', orderStr);
    console.log('pay_log requestPayment, 接收到的参数 ', JSON.stringify(orderStr))
    let _orderStr = ''
    if (typeof orderStr === 'string') {
      _orderStr = orderStr
    } else {
      _orderStr = JSON.stringify(orderStr)
    }
    let data : paymentService.PayResult | BusinessError = {}
    try {
      Logger.info('pay_log requestPayment 调用执行, 传参 ', _orderStr);
      console.log('pay_log 调用执行, 传参 ', _orderStr)
      data = await paymentService.requestPayment(context, _orderStr, 'AP') // 正式调用
      Logger.info('pay_log requestPayment 执行成功');
    } catch (error) {
      Logger.info('pay_log requestPayment error', JSON.stringify(error));
      data = error
      callback.onFail(data)
    }
    Logger.info('pay_log requestPayment End', JSON.stringify(data));
    callback.onSuccess(data)
  }
}


const isAlipayAppExist = (): boolean => {
  let exist = false;
  try {
    let link = 'alipays://platformapi/startapp?appId=20000067';
    let data: boolean = bundleManager.canOpenLink(link);
    exist = data;
    Logger.info('pay_log', 'canOpenLink successfully: %{public}s', JSON.stringify(data));
  } catch (error) {
    let message = (error as BusinessError).message;
    Logger.error('pay_log', 'canOpenLink failed: %{public}s', message);
    exist = false;
  }
  return exist
}

const isWechatAppExist = (): boolean => {
  let exist = false;
  try {
    let link = 'weixin://scanqrcode';
    let data: boolean = bundleManager.canOpenLink(link);
    exist = data;
    Logger.info('pay_log', 'canOpenLink successfully: %{public}s', JSON.stringify(data));
  } catch (error) {
    let message = (error as BusinessError).message;
    Logger.error('pay_log', 'canOpenLink failed: %{public}s', message);
    exist = false;
  }
  return exist
}
