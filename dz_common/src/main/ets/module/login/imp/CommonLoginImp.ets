import { IHuaweiLoginResponse, IHuaweiTokenResponse } from '../../../models/ResponseModels';
import { AtomicLoginHttpUtil } from '../../../utils/HttpUtil';
import { http } from '@kit.NetworkKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { LogUtil } from '../../../utils/LogUtil';

const TAG = 'CommonLoginImp'

export class CommonLoginImp {
  /*
   *获取应用级登录凭证
   * */
  static getEventHwAuthorization(requestData: string): Promise<IHuaweiTokenResponse> {
    return new Promise((resolve, reject) => {
      let httpUtil = new AtomicLoginHttpUtil({ baseURL: 'https://oauth-login.cloud.huawei.com' })
      httpUtil.request("/oauth2/v3/token", http.RequestMethod.POST,
        {
          header: {
            'Content-Type': 'application/x-www-form-urlencoded'
          },
          extraData: requestData
        }).then((response) => {
        const returnData: IHuaweiTokenResponse = JSON.parse(response["result"] as string) as IHuaweiTokenResponse
        LogUtil.i(TAG, "getDiscoveryPreList end:", returnData)
        resolve(returnData)
      }).catch((err: BusinessError) => {
        LogUtil.i(TAG, "getDiscoveryPreList err:", err)
        reject(err)
      })
    })
  }

  /*
   *获取 UnionID，OpenID，华为账号绑定的手机号码及其相关信息
   * */
  static getUserInfo(access_token: string): Promise<IHuaweiLoginResponse> {
    return new Promise((resolve, reject) => {
      let httpUtil = new AtomicLoginHttpUtil({ baseURL: 'https://account.cloud.huawei.com' })
      httpUtil.request("/rest.php?nsp_svc=GOpen.User.getInfo", http.RequestMethod.POST,
        {
          header: {
            'Content-Type': 'application/x-www-form-urlencoded'
          },
          extraData: `access_token=${encodeURIComponent(access_token)}`
        }).then((response) => {
        const returnData: IHuaweiLoginResponse = JSON.parse(response["result"] as string) as IHuaweiLoginResponse
        LogUtil.i(TAG, "getDiscoveryPreList end:", returnData)
        resolve(returnData)
      }).catch((err: BusinessError) => {
        LogUtil.i(TAG, "getDiscoveryPreList err:", err)
        reject(err)
      })
    })
  }
}