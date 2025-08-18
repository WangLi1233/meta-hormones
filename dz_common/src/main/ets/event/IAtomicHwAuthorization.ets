import { BusinessError } from '@kit.BasicServicesKit'
import { IAppConfig } from '../models/HwAuthorizationConfig'
import { IHuaweiLoginResponse } from '../models/ResponseModels'

export interface IAtomicHwAuthorization {

  getAppConfig(): IAppConfig

  /*
   * 同意授权
   * */
  agreeAuthorization(userInfo: IHuaweiLoginResponse): void

  /*
   * 拒绝授权
   * */
  rejectAuthorization(err: BusinessError): void
}