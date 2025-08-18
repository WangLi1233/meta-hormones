import { BusinessError } from '@kit.BasicServicesKit'
import { IHuaweiLoginResponse } from './ResponseModels'

export interface IAppConfig {
  clientId?: string
  clientSecret?: string
}


export interface IHwAuthorizationConfig extends IAppConfig {
  agreeAuthorization?: (userInfo: IHuaweiLoginResponse) => void
  rejectAuthorization?: (err: BusinessError) => void
}