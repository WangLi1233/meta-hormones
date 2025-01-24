import { ILoadIntercept } from 'commonweb';
import { InterceptHelper } from 'commonweb/src/main/ets/common/web/intercept/IRequestIntercept';


export class CustomLoadIntercept implements ILoadIntercept {
  priority(): number {
    return 0
  }

  onIntercept(helper: InterceptHelper, data: WebResourceRequest): boolean {
    return false
  }
}

export class CustomLoadIntercept2 implements ILoadIntercept {
  priority(): number {
    return 1
  }

  onIntercept(helper: InterceptHelper, data: WebResourceRequest): boolean {
    return false
  }
}