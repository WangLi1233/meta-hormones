import { JSON } from '@kit.ArkTS'
import { JSBridgeCallback } from '../callback/JSBridgeCallback'
import { WebBridgeListener } from '../callback/WebBridgeListener'
import { BaseBridgeData, JSBridgeCode } from './BaseBridgeData'

export type JSMethodData = Record<string, string | object> | boolean | number | string | object | undefined | null

type JSMethodParam = (data: JSMethodData, callback: JSBridgeCallback) => void | BaseBridgeData
type JsCallback = (jsMethodName: string, data: Object) => void

export class BaseJSBridgeObject {
  private methodList: Record<string, JSMethodParam> = {}
  public jsCallback?: JsCallback
  private methodClick?: Record<string, number>
  public listener?: WebBridgeListener

  public setListener(listener: WebBridgeListener) {
    this.listener = listener
  }

  public onDetroy() {
    this.methodList = {}
    this.jsCallback = undefined
    this.methodClick = undefined
  }

  constructor(callback?: JsCallback) {
    this.jsCallback = callback
  }

  public addMethod(methodName: string, param: JSMethodParam) {
    if (!this.methodList) {
      this.methodList = {}
    }
    this.methodList[methodName] = param
  }

  public jsBridgeMethod(data: Record<string, Object>): void | BaseBridgeData {
    try {
      if (typeof data === "string") {
        let paramData = JSON.parse(data) as Record<string, Object>
        return this.bridgeMethod(paramData, false)
      } else {
        return this.bridgeMethod(data, false)
      }
    } catch (err) {
      this.log("jsBridgeMethod err", err)
    }
  }

  public asyncJsBridgeMethod(data: Record<string, Object>) {
    try {
      if (typeof data === "string") {
        let paramData = JSON.parse(data) as Record<string, Object>
        this.bridgeMethod(paramData, true)
      } else {
        this.bridgeMethod(data, true)
      }
    } catch (err) {
      this.log("asyncJsBridgeMethod err", err)
    }
  }

  public log(...data: Object[]) {

  }

  /**
   * bridgeCode
   * bridgeData
   * appMethodName
   * jsMethodName
   * bridgeFlagData
   * @param data
   * @returns
   */
  public bridgeMethod(data: Record<string, Object>, isAsync: boolean): void | BaseBridgeData {
    this.log("isAsync:" + isAsync + " js to app", data)
    // const bridgeCode = data["bridgeCode"]
    const bridgeData = data["bridgeData"] as Record<string, Object>
    const appMethodName = data["appMethodName"] as string
    const jsMethodName = data["jsMethodName"] as string
    const bridgeFlagData = data["bridgeFlagData"]
    const noFastClick = data["noFastClick"]
    if (noFastClick) {
      if (!this.methodClick) {
        this.methodClick = {}
      }
      let clickInterval = data["clickInterval"]
      if (clickInterval == undefined || clickInterval == null || clickInterval < 0) {
        clickInterval = 1500
      }
      const preTime = this.methodClick[appMethodName] as number
      const nowTime = new Date().getTime()

      if (preTime && nowTime - preTime < clickInterval) {
        this.log("isAsync:" + isAsync + " js to app fastClick")
        return
      }
      this.methodClick[appMethodName] = nowTime
    }


    const resultData = new BaseBridgeData()
    const callback: JSBridgeCallback = {
      onSuccess: (data: JSMethodData): void | BaseBridgeData => {
        const res =
          this.newMethod(resultData, JSBridgeCode.success, data, appMethodName, jsMethodName, bridgeFlagData, isAsync)
        if (!isAsync) {
          return res
        }
      },
      onFail: (data: JSMethodData): void | BaseBridgeData => {
        const res =
          this.newMethod(resultData, JSBridgeCode.fail, data, appMethodName, jsMethodName, bridgeFlagData, isAsync)
        if (!isAsync) {
          return res
        }
      },
      onCallback: (code: number, data: JSMethodData): void | BaseBridgeData => {
        const res = this.newMethod(resultData, code, data, appMethodName, jsMethodName, bridgeFlagData, isAsync)
        if (!isAsync) {
          return res
        }
      }
    }
    const method = this.methodList?.[appMethodName]
    if (!method) {
      this.log("isAsync:" + isAsync + " " + appMethodName + " does not exist")
      return
    }
    const result = method?.(bridgeData, callback) as BaseBridgeData

    if (isAsync) {
      return
    }
    this.log("app to js", result)
    return result
  }

  private newMethod(resultData: BaseBridgeData, bridgeCode: number, data: JSMethodData,
    appMethodName: string, jsMethodName: string, bridgeFlagData: Object, isAsync: boolean): void | BaseBridgeData {
    resultData.bridgeCode = bridgeCode
    resultData.bridgeData = data
    resultData.appMethodName = appMethodName
    resultData.jsMethodName = jsMethodName
    resultData.bridgeFlagData = bridgeFlagData
    this.jsCallback?.(jsMethodName, resultData)
    if (!isAsync) {
      return resultData
    }
  }
}