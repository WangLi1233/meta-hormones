import display from '@ohos.display'
import { window } from '@kit.ArkUI'
import { BusinessError } from '@kit.BasicServicesKit'
import { LogUtil } from './LogUtil'

/**
 * @des 屏幕相关
 * @author ZhangYiChi
 * @date 2024/7/11 9:36
 */
export class ScreenUtil {
  static readonly NAV_HEIGHT_KEY: string = "navigation_height"
  static readonly NAV_INDICATOR_HEIGHT_KEY: string = "navigation_indicator_height"
  static readonly STATUS_BAR_HEIGHT_KEY: string = "status_bar_height"
  static readonly STATUS_BAR_VISIBLE_KEY: string = "status_bar_visible"
  static readonly NAV_VISIBLE_KEY: string = "navigation_visible"
  static readonly ENABLE_FULL_SCREEN: string = "is_window_layout_full_screen"
  static readonly BOTTOM_NAV_HEIGHT_KEY: string = "bottom_navigation_layout_height_key"
  static readonly BAR_PROPERTIES_KEY: string = "bar_properties_key"
  private static readonly TAG: string = "ScreenUtil"

  /**
   * 初始化工具
   * @param component
   */
  public static async init(component?: Object) {
    try {
      let lastWindow: window.Window = await window.getLastWindow(getContext(component))
      let localArea: window.AvoidArea = lastWindow.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM)
      let navIndicatorArea = lastWindow.getWindowAvoidArea(window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR)
      ScreenUtil.saveStatusBarHeight(localArea.visible ? localArea.topRect.height : 0)
      ScreenUtil.saveNavBarHeight(localArea.visible ? localArea.bottomRect.height : 0)
      ScreenUtil.saveNavIndicatorHeight(navIndicatorArea.visible ? navIndicatorArea.bottomRect.height : 0)
      LogUtil.i(ScreenUtil.TAG, `${navIndicatorArea.visible}       |||    ${navIndicatorArea.bottomRect.height} `)
      try {
        lastWindow.on('avoidAreaChange', (data) => {
          if (data.type === window.AvoidAreaType.TYPE_SYSTEM) {
            let area: window.AvoidArea = data.area
            ScreenUtil.saveStatusBarHeight(area.visible ? area.topRect.height : 0)
            ScreenUtil.saveNavBarHeight(area.visible ? area.bottomRect.height : 0)
          } else if (data.type === window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR) {
            let area: window.AvoidArea = data.area
            ScreenUtil.saveNavIndicatorHeight(navIndicatorArea.visible ? navIndicatorArea.bottomRect.height : 0)
          }
        });
        lastWindow.setWindowSystemBarProperties(ScreenUtil.getAppBarProperties());
      } catch (exception) {
        LogUtil.e(ScreenUtil.TAG, 'init Failed to enable the listener for system avoid area changes. Cause: ' +
        JSON.stringify(exception));
      }
    } catch (error) {
      LogUtil.e(ScreenUtil.TAG, 'init Failed to obtain the window properties. Cause: ' + JSON.stringify(error));
    }
  }

  // statusBarColor?: string = '#ff00ff'
  // navigationBarColor: string = '#00ff00'
  // statusBarContentColor: string = '#ffffff'
  // navigationBarContentColor: string = '#00ffff'
  // isStatusBarLightIcon: boolean = true
  // isNavigationBarLightIcon: boolean = true
  /**
   * 设置导航栏和状态样式
   * @param styles
   * @param component
   */
  static setSystemBarStyle(styles: AppBarProperties, component?: Object) {
    try {
      window.getLastWindow(getContext(component), (err: BusinessError, data) => {
        const errCode: number = err.code;
        if (errCode) {
          LogUtil.e(ScreenUtil.TAG, 'Failed to obtain the top window. Cause: ' + JSON.stringify(err));
          return;
        }
        let promise = data.setWindowSystemBarProperties(styles);
        promise.then(() => {

        }).catch((err: BusinessError) => {
          LogUtil.e(ScreenUtil.TAG,
            'changeSystemBarStyle Failed to set the system bar properties. Cause: ' + JSON.stringify(err));
        });
      });

    } catch (exception) {
      LogUtil.e(ScreenUtil.TAG,
        'changeSystemBarStyle Failed to set the system bar properties. Cause: ' + JSON.stringify(exception));
    }
  }

  /**
   * 设置为全屏/沉浸式布局
   * 不避让导航栏和状态栏
   * TODO 未测试
   * @param component
   */
  public static setFullScreen(component?: Object) {
    ScreenUtil.changeFullScreen(true, component)
  }

  /**
   * 取消全屏
   * TODO 未测试
   * @param component
   */
  public static setUnFullScreen(component?: Object) {
    ScreenUtil.changeFullScreen(false, component)
  }

  /**
   * 改变导航栏显示隐藏
   * TODO 未测试
   * @param enable
   * @param component
   */
  public static setNavigationEnable(enable: boolean, component?: Object) {
    let names: Array<'status' | 'navigation'> = [];
    if (ScreenUtil.isNavigationEnable() == enable) {
      return
    } else {
      if (enable) {
        names.push('navigation')
      }
    }
    if (ScreenUtil.isStatusBarEnable()) {
      names.push('status')
    }
    ScreenUtil.changeSystemBarEnable(names, component)
  }

  /**
   * 改变状态栏显示隐藏
   * TODO 未测试
   * @param enable
   * @param component
   */
  public static setStatusBarEnable(enable: boolean, component?: Object) {
    let names: Array<'status' | 'navigation'> = [];
    if (ScreenUtil.isStatusBarEnable() == enable) {
      return
    } else {
      if (enable) {
        names.push('status')
      }
    }
    if (ScreenUtil.isStatusBarEnable()) {
      names.push('navigation')
    }
    ScreenUtil.changeSystemBarEnable(names, component)
  }

  /**
   * 是否沉浸式
   * 此时状态栏和导航栏显示，布局重叠
   * @returns
   */
  public static isFullScreen(): boolean {
    return AppStorage.get(ScreenUtil.ENABLE_FULL_SCREEN) ?? false
  }

  public static getBottomAvoidHeight(offset: number = 0) {
    return ScreenUtil.getNavigationHeight() + ScreenUtil.getNavIndicatorHeight() + offset
  }

  /**
   * 状态栏是否可见
   * @returns
   */
  public static isStatusBarEnable(): boolean {
    return AppStorage.get(ScreenUtil.STATUS_BAR_VISIBLE_KEY) ?? true
  }

  /**
   * 导航栏是否可见
   * @returns
   */
  public static isNavigationEnable(): boolean {
    return AppStorage.get(ScreenUtil.NAV_VISIBLE_KEY) ?? true
  }

  /**
   * 导航栏高度
   * 不可见 将返回0
   * @returns vp
   */
  public static getNavigationHeight(): number {
    return AppStorage.get(ScreenUtil.NAV_HEIGHT_KEY) ?? 0
  }


  /**
   * 状态栏高度
   * 不可见 将返回0
   * @returns vp
   */
  public static getStatusBarHeight(offset: number = 0): number {
    return Number(AppStorage.get(ScreenUtil.STATUS_BAR_HEIGHT_KEY)) + offset
  }

  static getBottomNavHeight(offset: number = 0): number {
    return Number(AppStorage.get(ScreenUtil.BOTTOM_NAV_HEIGHT_KEY)) + offset
  }

  public static getNavIndicatorHeight(offset: number = 0): number {
    return Number(AppStorage.get(ScreenUtil.NAV_INDICATOR_HEIGHT_KEY)) + offset
  }

  public static getAppBarProperties(): AppBarProperties {
    return AppStorage.get(ScreenUtil.BAR_PROPERTIES_KEY) ?? {}
  }

  /**
   * 返回屏幕高度 VP
   * @returns
   */
  public static getHeight(): number {
    return px2vp(display.getDefaultDisplaySync().height)
  }

  public static getHeightPx(): number {
    return display.getDefaultDisplaySync().height
  }

  /**
   * 返回屏幕宽度 VP
   */
  public static getWidth(): number {
    return px2vp(display.getDefaultDisplaySync().width)
  }

  public static getWidthPx(): number {
    return display.getDefaultDisplaySync().width
  }

  public static halfWidth(): number {
    return px2vp(display.getDefaultDisplaySync().width / 2)
  }

  public static halfHeight(): number {
    return px2vp(display.getDefaultDisplaySync().height / 2)
  }

  /**
   * 设置底部导航栏 + Tab的高度
   * @param height
   * @returns
   */
  public static setBottomNavLayoutHeight(height: number) {
    AppStorage.setOrCreate(ScreenUtil.BOTTOM_NAV_HEIGHT_KEY, height)
  }

  public static saveAppBarProperties(value: AppBarProperties) {
    AppStorage.setOrCreate(ScreenUtil.BAR_PROPERTIES_KEY, value)
  }

  private static changeFullScreen(isFullScreen: boolean, component?: Object) {
    try {
      window.getLastWindow(getContext(component), (err: BusinessError, data) => {
        const errCode: number = err.code;
        if (errCode) {
          LogUtil.e(ScreenUtil.TAG, 'Failed to obtain the top window. Cause: ' + JSON.stringify(err));
          return;
        }
        data.setWindowLayoutFullScreen(isFullScreen, (err: BusinessError) => {
          const errCode: number = err.code;
          if (errCode) {
            LogUtil.e(ScreenUtil.TAG,
              'Failed to set the window layout to full-screen mode. Cause:' + JSON.stringify(err));
            return;
          }
          ScreenUtil.saveFullScreenStatus(isFullScreen)
        });
      });
    } catch (exception) {
      LogUtil.e(ScreenUtil.TAG, 'Failed to obtain the top window. Cause: ' + JSON.stringify(exception));
    }
  }

  /**
   * 导航栏、状态栏
   * TODO 未测试
   */
  private static changeSystemBarEnable(enable: Array<'status' | 'navigation'>, component?: Object) {
    window.getLastWindow(getContext(component), (err: BusinessError, data) => {
      const errCode: number = err.code;
      if (errCode) {
        LogUtil.e(ScreenUtil.TAG,
          'setSystemBarEnable Failed to obtain the top window. Cause: ' + JSON.stringify(err));
        return;
      }
      let names: Array<'status' | 'navigation'> = enable;
      data.setWindowSystemBarEnable(names, (err: BusinessError) => {
        const errCode: number = err.code;
        if (errCode) {
          console.error('setSystemBar EnableFailed to set the system bar to be invisible. Cause:' +
          JSON.stringify(err));
          return;
        }
        if (names.length == 1) {
          if (names[0] == 'status') {
            ScreenUtil.saveStatusBarEnable(true)
            ScreenUtil.saveNavigationBarEnable(false)
          } else if (names[0] == 'navigation') {
            ScreenUtil.saveStatusBarEnable(false)
            ScreenUtil.saveNavigationBarEnable(true)
          }
        } else if (names.length >= 1) {
          ScreenUtil.saveStatusBarEnable(true)
          ScreenUtil.saveNavigationBarEnable(true)
        } else {
          ScreenUtil.saveStatusBarEnable(false)
          ScreenUtil.saveNavigationBarEnable(false)
        }
      });
    });
  }

  private static saveFullScreenStatus(status: boolean) {
    AppStorage.setOrCreate(ScreenUtil.ENABLE_FULL_SCREEN, status)
  }

  private static saveNavBarHeight(height: number) {
    AppStorage.setOrCreate(ScreenUtil.NAV_HEIGHT_KEY, px2vp(height))
  }

  private static saveNavIndicatorHeight(height: number) {
    AppStorage.setOrCreate(ScreenUtil.NAV_INDICATOR_HEIGHT_KEY, px2vp(height))
  }

  private static saveStatusBarHeight(height: number) {
    AppStorage.setOrCreate(ScreenUtil.STATUS_BAR_HEIGHT_KEY, px2vp(height))
  }

  private static saveStatusBarEnable(enable: boolean) {
    AppStorage.setOrCreate(ScreenUtil.STATUS_BAR_VISIBLE_KEY, enable)
  }

  private static saveNavigationBarEnable(enable: boolean) {
    AppStorage.setOrCreate(ScreenUtil.NAV_VISIBLE_KEY, enable)
  }
}

export interface AppBarProperties extends window.SystemBarProperties {}