import { webview } from '@kit.ArkWeb';
import { UIUtils } from '@ohos.arkui.StateManagement';
import { BaseJSBridgeObject } from './BaseJSBridgeObject';
import { BaseWebAttributeModifier } from './BaseWebAttributeModifier';

export class BaseWebConfig {
  protected modifier?: BaseWebAttributeModifier
  public controller?: webview.WebviewController;
  public src?: string | Resource;
  public jsBridge?: BaseJSBridgeObject = new BaseJSBridgeObject()
  public javaScriptProxy?: JavaScriptProxy = {
    object: this.jsBridge,
    name: this.getBridgeMethodName(),
    methodList: ["bridgeMethod"],
    asyncMethodList: ["asyncBridgeMethod"],
    controller: this.controller,
  } as JavaScriptProxy
  javaScriptAccess: boolean = true
  onlineImageAccess: boolean = true
  domStorageAccess: boolean = true
  databaseAccess: boolean = true

  constructor(src?: string | Resource, controller?: webview.WebviewController) {
    this.src = src
    this.controller = controller
  }

  init(src: string | Resource, controller: webview.WebviewController) {
    this.src = src
    this.controller = controller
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
    return "jsBridgeMethod"
  }
}