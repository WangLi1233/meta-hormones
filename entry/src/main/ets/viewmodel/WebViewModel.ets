import { Logger, SPUtils, Toast } from 'commonbase'
import { SPKey } from '../constant/Constant'
import { locationPermissionsArray } from '../utils/Location'
import { permissionManager } from '../utils/PermissionManager'
import { WebState } from '../web/constant/WebState'

export const TAG = "IndexViewModel"

@ObservedV2
export class WebViewModel {
  @Trace errorRetryCount = 3
  @Trace webState: WebState = WebState.loading
  @Trace loadProgress: number = 0
  @Trace showProgressBar: boolean = false
  private locationState: boolean = false

  public setLoadingProgress(progress: number, showProgressBar?: boolean) {
    this.loadProgress = Math.max(this.loadProgress, progress)
    if (showProgressBar != undefined || showProgressBar != null) {
      this.showProgressBar = showProgressBar
    }
    if (this.loadProgress >= 100) {
      setTimeout(() => {
        this.showProgressBar = false
      }, 500)
    }
  }

  async locationStateManage(event: OnGeolocationShowEvent) {
    let checkPass: boolean = permissionManager.checkPermissions(locationPermissionsArray)
    this.locationState = checkPass
    if (checkPass) {
      event.geolocation.invoke(event.origin, this.locationState, false)
      return
    }
    try {
      this.locationState = await permissionManager.requestPermissions(locationPermissionsArray)
      // event.geolocation.invoke(event.origin, this.locationState, true)
      if (this.locationState) {
        event.geolocation.invoke(event.origin, this.locationState, false)
      }else{
        this.deindPer()
      }
    } catch (err) {
      this.deindPer()
      Logger.debug(TAG, "FUCK", err)
      event.geolocation.invoke(event.origin, false, false)
      Logger.debug(TAG, "FUCK", 'locationStateManage异常错误', err)
    }
  }

  private deindPer(){
    let locationStorage = SPUtils.getBoolean(SPKey.PERMISSION_REQUEST_STATUS, false)
    if (!this.locationState) {
      if (!locationStorage) {
        AlertDialog.show({
          title: '开启权限',
          message: '位置权限已关闭，请允许我们访问您的位置信息，否则将无法使用部分功能。',
          primaryButton: {
            value: '打开设置页',
            action: () => {
              permissionManager.openPermissionSettingPage()
            }
          },
          secondaryButton: {
            value: '取消',
            action: () => {
              SPUtils.putBoolean(SPKey.PERMISSION_REQUEST_STATUS, true)
              Toast.show('由于您拒绝了定位请求我们无法为您提供基于位置的服务，请在设置中重新考虑。')
            }
          },
          cancel: () => {
            SPUtils.putBoolean(SPKey.PERMISSION_REQUEST_STATUS, true)
          }
        })
      }
    }
  }
}