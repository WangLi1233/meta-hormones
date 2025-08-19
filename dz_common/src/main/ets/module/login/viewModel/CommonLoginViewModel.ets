import { AtomicLoginHelper } from '../../../helper/AtomicLoginHelper'
import { IAppInfo } from '../../../models/AppInfo'

@ObservedV2
export class CommonLoginViewModel {
  @Trace isAgree: boolean = false //是否同意隐私协议
  @Trace showPrivacyModal: boolean = false //是否打开隐私协议弹窗
  helper: AtomicLoginHelper = new AtomicLoginHelper()
  @Trace appInfo?: IAppInfo
}