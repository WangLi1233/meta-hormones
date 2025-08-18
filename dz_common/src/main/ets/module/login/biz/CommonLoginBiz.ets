import { BaseBiz } from '../../../base/biz/BaseBiz';
import { functionalButtonComponentManager } from '@kit.ScenarioFusionKit';
import { IHuaweiLoginResponse, IHuaweiTokenResponse } from '../../../models/ResponseModels';
import { LogUtil } from '../../../utils/LogUtil';
import { IAppConfig } from '../../../models/HwAuthorizationConfig';
import { CommonLoginImp } from '../imp/CommonLoginImp';

const TAG: string = "CommonLoginBiz";

export class CommonLoginBiz extends BaseBiz {
  /*
   * 同意授权
   * */
  async agreeAuthorization(data: functionalButtonComponentManager.GetPhoneNumberResult, appConfig: IAppConfig,
    callback: Callback<IHuaweiLoginResponse>) {
    try {
      if (data.code) {
        let userInfo: IHuaweiLoginResponse | undefined = undefined
        if (appConfig.clientId != undefined && appConfig.clientSecret != undefined) {
          const requestData =
            `${"code"}=${encodeURIComponent(data.code!)}&${"client_secret"}=${encodeURIComponent(appConfig.clientSecret)}&${"client_id"}=${encodeURIComponent(appConfig.clientId)}&${"grant_type"}=${encodeURIComponent("authorization_code")}`;
          const dataResult: IHuaweiTokenResponse | undefined = await CommonLoginImp.getEventHwAuthorization(requestData)
          let res = await CommonLoginImp.getUserInfo(dataResult?.access_token)
          userInfo = this.mapper(data.code!, res)
        } else {
          userInfo = this.mapper(data.code!)
          LogUtil.i(TAG, "clientId or clientSecret is null")
        }
        callback(userInfo)
      } else {
        callback(undefined)
        LogUtil.i(TAG, " code is null")
      }

    } catch (err) {
      LogUtil.e(TAG, err)
    }

  }

  /*
   * 变量映射方法
   * */
  mapper(data: string, requestData?: IHuaweiLoginResponse): IHuaweiLoginResponse {
    return {
      code: data,
      openID: requestData?.openID,
      unionID: requestData?.unionID,
      mobileNumber: requestData?.mobileNumber,
      purePhoneNumber: requestData?.purePhoneNumber,
      phoneCountryCode: requestData?.phoneCountryCode
    }
  }
}