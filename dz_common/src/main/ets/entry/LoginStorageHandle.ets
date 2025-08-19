import { authentication } from '@kit.AccountKit';
import { util } from '@kit.ArkTS';
import { LogUtil } from '../utils/LogUtil';

let TAG: string = 'LoginStorageHandle'


/**
 * @des 获取OPENID
 * @author SQD
 * @date 2025/8/18
 */

export class LoginStorageHandle {
  private static async getHuaweiOpenId(): Promise<string | undefined> {
    // 创建授权请求，并设置参数
    const authRequest = new authentication.HuaweiIDProvider().createAuthorizationWithHuaweiIDRequest()
    // 获取手机号需要传如下scope，传参数之前需要先申请对应scope权限，才能返回对应数据
    authRequest.scopes = ['phone']
    // 获取code需传如下permission
    authRequest.permissions = ['serviceauthcode']
    // 用户是否需要登录授权，该值为true且用户未登录或未授权时，会拉起用户登录或授权页面
    authRequest.forceAuthorization = true
    // 用于防跨站点请求伪造
    authRequest.state = util.generateRandomUUID()
    // Execute login request
    let controller = new authentication.AuthenticationController()
    try {
      let data = await controller.executeRequest(authRequest)
      const authorizationWithHuaweiIDResponse = data as authentication.AuthorizationWithHuaweiIDResponse
      const state = authorizationWithHuaweiIDResponse.state
      if (state != undefined && authRequest.state != state) {
        LogUtil.e(TAG, '授权失败。状态不同，响应状态', state)
      }
      const authorizationWithHuaweiIDCredential = authorizationWithHuaweiIDResponse.data!
      const openID = authorizationWithHuaweiIDCredential.openID
      if (openID) {
        LogUtil.d(TAG, '身份验证成功。', openID)
      } else {
        LogUtil.d(TAG, '身份验证失败。')
      }
      return openID
    } catch (err) {
      LogUtil.e(TAG, '华为账号登录错误', err)
      if (err.code == authentication.AuthenticationErrorCode.ACCOUNT_NOT_LOGGED_IN) {
        // HUAWEI ID 未登录，建议跳转到登录引导页面
      }
      return undefined
    }
  }
}
