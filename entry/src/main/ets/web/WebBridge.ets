import { BaseJSBridgeObject } from "commonweb/src/main/ets/common/web/base/BaseJSBridgeObject";
import { hilog } from "@kit.PerformanceAnalysisKit";
import { webview } from "@kit.ArkWeb";
import { Logger } from "commonbase/src/main/ets/common/utils/Logger";
import { WebBridgeListener, WebBridgeType } from "./listener/WebBridgeListener";

const TAG = "jsBridge"

export class WebBridge extends BaseJSBridgeObject {
  listener?:WebBridgeListener
  controller?: webview.WebviewController

  constructor(controller?: webview.WebviewController) {
    super()
    this.controller = controller
    this.addMethod("login", (data: Record<string, Object>, callback) => {
      hilog.info(0x000000, '=========login=', JSON.stringify(data))
      let base: Record<string, string> = {
        "name": "张三"
      }
      return callback.onSuccess(base)
    })
    this.addMethod("logout", (data: Record<string, Object>, callback) => {
      hilog.info(0x000000, '=========logout=', JSON.stringify(data))
      let base: Record<string, string> = {
        "name": "李四"
      }
      return callback.onFail(base)
    })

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
  }

  public log(...data: Object[]): void {
    Logger.info(TAG, ...data)
  }
  public setListener(listener:WebBridgeListener){
    this.listener=this.listener
  }
}