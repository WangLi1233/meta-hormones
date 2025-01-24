import { webview } from "@kit.ArkWeb"
import { UIContext } from "@ohos.arkui.UIContext"

export interface InterceptHelper {
  context: Context,
  uiContext: UIContext,
  controller: webview.WebviewController,
}

export interface IRequestIntercept {

  priority(): number

  onIntercept(helper: InterceptHelper, request: WebResourceRequest): WebResourceResponse | null

}