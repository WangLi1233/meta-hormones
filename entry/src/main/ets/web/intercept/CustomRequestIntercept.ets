import { IRequestIntercept } from 'commonweb';
import { InterceptHelper } from 'commonweb/src/main/ets/common/web/intercept/IRequestIntercept';

export class CustomRequestIntercept implements IRequestIntercept {
  priority(): number {
    return 0
  }

  onIntercept(helper: InterceptHelper, request: WebResourceRequest): WebResourceResponse | null {
    return null
  }
}

export class CustomRequestIntercept2 implements IRequestIntercept {
  onIntercept(helper: InterceptHelper, request: WebResourceRequest): WebResourceResponse | null {
    return null
  }

  priority(): number {
    return 1
  }
}
