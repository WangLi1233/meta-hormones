import { BaseJSBridgeObject } from 'commonweb/src/main/ets/common/web/base/BaseJSBridgeObject';
import { webview } from '@kit.ArkWeb';
import { Logger } from 'commonbase/src/main/ets/common/utils/Logger';
import { WebBridgeType } from './listener/WebBridgeListener';
import { common } from '@kit.AbilityKit'
import { call } from '@kit.TelephonyKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG = "jsBridge"

export class WebBridge extends BaseJSBridgeObject {

  controller?: webview.WebviewController

  constructor(controller?: webview.WebviewController) {
    super()
    this.controller = controller

    this.addMethod("getCookie", (data: Record<string, Object>, callback) => {
      const url = data["url"] as string
      const incognito = data["incognito"] as boolean
      let value = webview.WebCookieManager.fetchCookieSync(url, incognito);
      const result: Record<string, Object> = {
        "data": value
      }
      return callback.onSuccess(result)
    })

    this.addMethod("setCookie", (data: Record<string, Object>, callback) => {
      const url = data["url"] as string
      const value = data["value"] as string
      const incognito = data["incognito"] as boolean
      webview.WebCookieManager.configCookieSync(url, value, incognito);
      callback.onSuccess({})
    })

    this.addMethod("showNetworkError", (data: Record<string, Object>, callback) => {
      this.listener?.callback(WebBridgeType.showNetwork,"")
      return callback.onSuccess({})
    })
    // 拉起发送邮箱功能
    this.addMethod("jsBridgeEmail", (data: Record<string, Object>, callback) => {
      const url = data["url"] as string
      let ctx = getContext(this) as common.UIAbilityContext;
      ctx.startAbility({
        action: 'ohos.want.action.sendToData',
        uri: url
      })
      return callback.onSuccess({})
    })
    // 拉起发送邮箱功能
    this.addMethod("jsBridgeCallMake", (data: Record<string, Object>, callback) => {
      const url = data["url"] as string
      call.makeCall(url, (err: BusinessError) => {
        if (!err) {
          console.log("make call success.");
        } else {
          console.log("make call fail, err is:" + JSON.stringify(err));
        }
      });
      return callback.onSuccess({})
    })

  }

  public log(...data: Object[]): void {
    Logger.info(TAG, ...data)
  }
}