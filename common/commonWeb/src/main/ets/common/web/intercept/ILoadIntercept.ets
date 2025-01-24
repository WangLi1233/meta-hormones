import { InterceptHelper } from "./IRequestIntercept"

export interface ILoadIntercept {
  priority(): number

  onIntercept(helper: InterceptHelper, data: WebResourceRequest): boolean
}