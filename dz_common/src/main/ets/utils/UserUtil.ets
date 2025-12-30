import { authentication } from "@kit.AccountKit";
import { BusinessError } from '@kit.BasicServicesKit';
import { LogUtil } from "./LogUtil";
import { SPUtils } from "./SPUtils";

/**
 * @des 描述
 * @author ZhangYiChi
 * @date 2025/12/29
 */
let TAG = ""

export class UserUtil {
  static loginWithHuaweiID() {
    // Create a login request and set parameters
    let loginRequest = new authentication.HuaweiIDProvider().createLoginWithHuaweiIDRequest();
    // Whether to forcibly launch the HUAWEI ID login page when the user is not logged in with the HUAWEI ID
    loginRequest.forceLogin = false;
    // Execute login request
    let controller = new authentication.AuthenticationController();
    controller.executeRequest(loginRequest).then((data) => {
      let loginWithHuaweiIDResponse = data as authentication.LoginWithHuaweiIDResponse;
      let authCode = loginWithHuaweiIDResponse.data?.authorizationCode;
      // Send authCode to the backend in exchange for unionID, session
      UserUtil.setOpenId(loginWithHuaweiIDResponse?.data?.openID ?? "")
      LogUtil.e('UserUtil', 'success: ', loginWithHuaweiIDResponse?.data?.openID ?? "");

    }).catch((error: BusinessError) => {
      LogUtil.e('UserUtil', 'error: %{public}s', JSON.stringify(error));
      if (error.code == authentication.AuthenticationErrorCode.ACCOUNT_NOT_LOGGED_IN) {
        // HUAWEI ID is not logged in, it is recommended to jump to the login guide page
      }
    });
  }

  private static setOpenId(openId: string) {
    SPUtils.putString("USER_OPENID", openId ?? "")
  }

  static getOpenId(): string {
    return SPUtils.getString("USER_OPENID", "")
  }
}
