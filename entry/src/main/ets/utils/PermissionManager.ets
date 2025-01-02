import { abilityAccessCtrl, bundleManager, common, Permissions } from '@kit.AbilityKit';
import { Logger } from 'commonbase/src/main/ets/common/utils/Logger';

class PermissionManager {
  checkPermissions(permissions: Permissions[]) {
    const bundleInfo = bundleManager.getBundleInfoForSelfSync(bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION)
    const tokenID = bundleInfo.appInfo.accessTokenId
    const atManager = abilityAccessCtrl.createAtManager()
    const grantStates = permissions.map(item => {
      return atManager.checkAccessTokenSync(tokenID, item)
    })
    return grantStates.every(v => v === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED)
  }

  async requestPermissions(permissions: Permissions[]) {
    const atManager = abilityAccessCtrl.createAtManager()
    const result = await atManager.requestPermissionsFromUser(getContext(), permissions)
    const isAuth = result.authResults.every(item => item === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED)
    return isAuth ? Promise.resolve(true) : Promise.reject(false)
  }

  openPermissionSettingPage() {
    const context = getContext() as common.UIAbilityContext
    const bundleInfo = bundleManager.getBundleInfoForSelfSync(bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION)
    try {
      context.startAbility({
        bundleName: 'com.huawei.hmos.settings',
        abilityName: 'com.huawei.hmos.settings.MainAbility',
        uri: 'application_info_entry',
        parameters: {
          pushParams: bundleInfo.name
        }
      })
    } catch (err) {
      Logger.info('PermissionManager', '权限申请打开设置页异常')
    }

  }
}

export const permissionManager = new PermissionManager()