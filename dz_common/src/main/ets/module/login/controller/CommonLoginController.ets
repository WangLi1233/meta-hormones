import { CommonLoginBiz } from '../biz/CommonLoginBiz';
import { AtomicLoginHelper } from '../../../helper/AtomicLoginHelper';
import { CommonLoginViewModel } from '../viewModel/CommonLoginViewModel';
import { BaseController } from '../../../base/controller/BaseController';
import { BusinessError } from '@kit.BasicServicesKit';
import { functionalButtonComponentManager } from '@kit.ScenarioFusionKit';
import { IHuaweiLoginResponse } from '../../../models/ResponseModels';
import { IAppInfo } from '../../../models/AppInfo';

export class CommonLoginController extends BaseController<CommonLoginViewModel> {
  biz: CommonLoginBiz = new CommonLoginBiz()

  setAtomicHelper(helper: AtomicLoginHelper) {
    this.viewModel.helper = helper
    return this
  }


  setAppInfo(appInfo: IAppInfo) {
    this.viewModel.appInfo = appInfo
    return this
  }

  getAtomicHelper() {
    return this.viewModel.helper
  }

  getAppInfo() {
    return this.viewModel.appInfo
  }


  /*
   * 同意授权
   * */
  agreeAuthorization(data: functionalButtonComponentManager.GetPhoneNumberResult) {
    let appConfig = this.viewModel.helper.getEventHwAuthorization()?.getAppConfig()
    if (appConfig) {
      this.biz.agreeAuthorization(data, appConfig,
        (userInfo: IHuaweiLoginResponse) => {
          this.viewModel.helper.getEventHwAuthorization()?.agreeAuthorization(userInfo)
        })
    }
  }

  /*
   * 拒绝授权
   * */
  rejectAuthorization(err: BusinessError) {
    this.viewModel.helper.getEventHwAuthorization()?.rejectAuthorization(err)
  }


  aboutToAppear(): void {

  }

  onPageShow(): void {
  }

  onPageHide(): void {
  }

  aboutToDisappear(): void {
  }

  onBackPress(): boolean | void {
  }
}