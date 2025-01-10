import { webview } from '@kit.ArkWeb';
import { UIUtils } from '@ohos.arkui.StateManagement';
import { BaseJSBridgeObject } from './BaseJSBridgeObject';
import { BaseWebAttributeModifier } from './BaseWebAttributeModifier';

export class BaseWebConfig {
  protected modifier?: BaseWebAttributeModifier
  public controller?: webview.WebviewController;
  public src?: string | Resource;
  public pageStartScript?: string;
  public pageEndScript?: string;
  public whiteScreenScript?: string;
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
    if(this.javaScriptProxy&&controller){
      this.javaScriptProxy.controller=controller
    }
    if (this.jsBridge?.jsCallback) {
      this.jsBridge.jsCallback = (jsMethodName: string, data: Object) => {
        this.controller?.runJavaScript(jsMethodName + "(" + data + ")")
      }
    }
  }

  init(src: string | Resource, controller: webview.WebviewController, pageStartScript: string, pageEndScript: string, whiteScreenScript: string, ) {
    this.src = src
    this.controller = controller
    this.pageStartScript = pageStartScript
    this.pageEndScript = pageEndScript
    this.whiteScreenScript = whiteScreenScript
    if(this.javaScriptProxy){
      this.javaScriptProxy.controller=this.controller
    }
  }

  public setJSBridgeObj(jsBridge: BaseJSBridgeObject) {
    this.jsBridge = jsBridge
    this.jsBridge.jsCallback = (jsMethodName: string, data: Object) => {
      this.controller?.runJavaScript(jsMethodName + "(" + data + ")")
    }
    this.javaScriptProxy.object = jsBridge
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

  public getAttribute() {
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
    return "jsBridge"
  }
}