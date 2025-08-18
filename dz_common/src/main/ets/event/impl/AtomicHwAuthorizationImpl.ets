import { IAppConfig, IHwAuthorizationConfig } from '../../models/HwAuthorizationConfig';
import { IAtomicHwAuthorization } from '../IAtomicHwAuthorization';
import { BusinessError } from '@kit.BasicServicesKit';
import { IHuaweiLoginResponse } from '../../models/ResponseModels';

export class AtomicHwAuthorizationImpl implements IAtomicHwAuthorization {
  private hwAuthorizationConfig: IHwAuthorizationConfig

  constructor(hwAuthorizationConfig?: IHwAuthorizationConfig) {
    this.hwAuthorizationConfig = hwAuthorizationConfig ?? {
      clientId: undefined,
      clientSecret: undefined,
      agreeAuthorization: () => {
      },
      rejectAuthorization: () => {
      }
    }
  }


  getAppConfig(): IAppConfig {
    let appConfig: IAppConfig = {
      clientId: this.hwAuthorizationConfig.clientId,
      clientSecret: this.hwAuthorizationConfig.clientSecret
    }
    return appConfig
  }

  /*
   * 同意授权
   * */
  agreeAuthorization(userInfo: IHuaweiLoginResponse): void {
    this.hwAuthorizationConfig.agreeAuthorization?.(userInfo)
  }


  /*
   * 拒绝授权
   * */
  rejectAuthorization(err: BusinessError): void {
    this.hwAuthorizationConfig.rejectAuthorization?.(err)
  }
}