import { abilityAccessCtrl, common, Permissions } from '@kit.AbilityKit';
import { Toast } from 'commonbase';
import { permissionManager } from './PermissionManager';

/*
 * @des 地理位置回调处理
 * @author LiHaoJia
 * @date 2025/03/14
 */
export class WebGeolocationImpl  {
  locationPermissionsArray: Array<Permissions> =
    ['ohos.permission.APPROXIMATELY_LOCATION', 'ohos.permission.LOCATION', 'ohos.permission.ACCELEROMETER'];

  async onWebGeolocationShow(event: OnGeolocationShowEvent) {
    if (event) {
      let res = await permissionManager.requestPermission(this.locationPermissionsArray)
      if (res.flag) {
        if (res.permissionList.length === 0) {
          event.geolocation.invoke(event.origin, true, false);
        } else {
          event.geolocation.invoke(event.origin, false, false);
        }
      } else {
        this.showDialog(res.permissionList, event)
      }
    }

  }

  onWebGeolocationHide(): void {
    Toast.show('用户未同意获取地理位置信息！')
  }


  /*
   * @des 询问弹窗
   * @param 需要二次弹窗的
   * @auth LiHaoJia
   * */
  async showDialog(permissions: Array<Permissions>, event: OnGeolocationShowEvent) {
    await AlertDialog.show({
      title: "开启权限",
      message: `地理位置权限已关闭，请允许我们开启对应权限，否则无法使用部分功能。`,
      primaryButton: {
        value: "取消",
        action: () => {
          event.geolocation.invoke(event.origin, false, false);
        }
      },
      secondaryButton: {
        value: "确定",
        fontColor: Color.Red,
        action: async () => {
          await this.requestAgainPermission(permissions, event)
        }
      },
      cancel: () => {
        event.geolocation.invoke(event.origin, false, false);
      }
    })
  }

  /*
   * @des 二次权限申请
   * @auth LiHaoJia
   * */
  async requestAgainPermission(permissions: Array<Permissions>,
    event: OnGeolocationShowEvent) {
    let atManager: abilityAccessCtrl.AtManager = abilityAccessCtrl.createAtManager();
    let context: Context = getContext() as common.UIAbilityContext;
    let result: abilityAccessCtrl.GrantStatus[] = []
    try {
      result = await atManager.requestPermissionOnSetting(context, permissions)
    } catch (err) {
      console.error(`Failed to check access token. Code is ${err.code}, message is ${err.message}`);
    }
    //如果存在二次申请权限失败的情况，则返回为false
    if (result.some(event => event === -1)) {
      event.geolocation.invoke(event.origin, false, false);
    } else {
      event.geolocation.invoke(event.origin, true, false);
    }
  }
}