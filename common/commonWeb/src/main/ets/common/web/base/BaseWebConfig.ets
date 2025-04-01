import { webview } from '@kit.ArkWeb';
import { UIUtils } from '@ohos.arkui.StateManagement';
import { BaseJSBridgeObject } from './BaseJSBridgeObject';
import { BaseWebAttributeModifier } from './BaseWebAttributeModifier';

export class BaseWebConfig {
  protected modifier?: BaseWebAttributeModifier
  public controller?: webview.WebviewController;
  public src?: string | Resource;
  private jsBridge?: BaseJSBridgeObject = new BaseJSBridgeObject()
  private javaScriptProxy: JavaScriptProxy = {
    object: this.jsBridge,
    name: this.getBridgeMethodName(),
    methodList: ["jsBridgeMethod"],
    asyncMethodList: ["asyncJsBridgeMethod"],
    controller: this.controller,
  } as JavaScriptProxy
  javaScriptAccess: boolean = true
  onlineImageAccess: boolean = true
  domStorageAccess: boolean = true
  databaseAccess: boolean = true

  constructor(src?: string | Resource, controller?: webview.WebviewController) {
    this.src = src
    this.controller = controller
    if (this.javaScriptProxy && controller) {
      this.javaScriptProxy.controller = controller
    }
    if (this.jsBridge?.jsCallback) {
      this.jsBridge.jsCallback = (jsMethodName: string, data: Object) => {
        this.controller?.runJavaScript(jsMethodName + "(" + JSON.stringify(data) + ")")
      }
    }
  }

  init(src: string | Resource, controller: webview.WebviewController) {
    this.src = src
    this.controller = controller
    if (this.javaScriptProxy) {
      this.javaScriptProxy.controller = this.controller
    }
  }

  public setJSBridgeObj(jsBridge: BaseJSBridgeObject) {
    this.jsBridge = jsBridge
    this.jsBridge.jsCallback = (jsMethodName: string, data: Object) => {
      this.controller?.runJavaScript(jsMethodName + "(" + JSON.stringify(data) + ")")
    }
    this.javaScriptProxy.object = jsBridge
  }

  public getJSBridge<T extends BaseJSBridgeObject>(): T {
    return this.jsBridge as T
  }

  public getJavaScriptProxy(): JavaScriptProxy {
    return this.javaScriptProxy
  }

  public setJavaScriptProxy(javaScriptProxy: JavaScriptProxy) {
    this.javaScriptProxy = javaScriptProxy
  }

  public setModifier(modifier: BaseWebAttributeModifier) {
    this.modifier = modifier
  }

  public getAttribute():BaseWebAttributeModifier {
    if (!this.modifier) {
      this.modifier = new BaseWebAttributeModifier()
    }
    return this.modifier
  }

  public getObservedModifier(): BaseWebAttributeModifier | undefined {
    if (!this.modifier) {
      return undefined
    }
    return UIUtils.makeObserved(this.modifier)
  }

  public getBridgeMethodName() {
    return "harmonyos"
  }
}