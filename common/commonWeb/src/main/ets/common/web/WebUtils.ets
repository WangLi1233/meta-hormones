import { BaseBridgeData, JSBridgeCode } from "./base/BaseBridgeData";
import { webview } from "@kit.ArkWeb";

export class WebUtils {
  public static runJavaScriptSuccess(controller: webview.WebviewController, jsMethodName: string,
    bridgeData?: Record<string, Object>) {
    const data = new BaseBridgeData()
    data.bridgeCode = JSBridgeCode.success
    data.jsMethodName = jsMethodName
    data.bridgeData = bridgeData ?? {}
    WebUtils.runJavaScript(controller,data)
  }

  public static runJavaScriptError(controller: webview.WebviewController, jsMethodName: string,
    bridgeData?: Record<string, Object>) {
    const data = new BaseBridgeData()
    data.bridgeCode = JSBridgeCode.fail
    data.jsMethodName = jsMethodName
    data.bridgeData = bridgeData ?? {}
    WebUtils.runJavaScript(controller,data)
  }

  public static runJavaScriptByCode(controller: webview.WebviewController, jsMethodName: string, bridgeCode: number,
    bridgeData?: Record<string, Object>) {
    const data = new BaseBridgeData()
    data.bridgeCode = bridgeCode
    data.jsMethodName = jsMethodName
    data.bridgeData = bridgeData ?? {}
    WebUtils.runJavaScript(controller,data)
  }

  public static runJavaScript(controller: webview.WebviewController, data: BaseBridgeData) {
    controller.runJavaScript(data.jsMethodName + "(" + data + ")")
  }
}