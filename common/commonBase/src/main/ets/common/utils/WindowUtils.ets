import { window } from '@kit.ArkUI';


export namespace WindowType {
  export const EntryWindow = "EntryWindow"
}

export class WindowUtils {
  private static windowMap: Map<string, WindowUtils> = new Map<string, WindowUtils>()
  private listener: Map<string, (isBackground: boolean, isTaskManagerPage: boolean) => void> =
    new Map<string, (isBackground: boolean, canSee: boolean) => void>()
  private isBackground_: boolean = false
  private isTaskManager_: boolean = false
  private isRegister = false
  private navigationIndicatorHeight = 0
  private statusHeight = 0

  static getEntryWindow(): WindowUtils {
    return WindowUtils.getWindow(WindowType.EntryWindow)
  }

  static getWindow(key: string): WindowUtils {
    let result = WindowUtils.windowMap.get(key)
    if (!result) {
      result = new WindowUtils()
      WindowUtils.windowMap.set(key, result)
    }
    return result
  }

  setWindowAvoidArea(windowClass: window.Window) {
    try {
      let avoidArea = windowClass.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM);
      this.statusHeight = avoidArea.topRect.height

      avoidArea = windowClass.getWindowAvoidArea(window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR);
      this.navigationIndicatorHeight = avoidArea.bottomRect.height
    } catch (exception) {
    }
  }

  getIndicatorHeight(): number {
    return this.navigationIndicatorHeight
  }

  getStatusHeight(): number {
    return this.statusHeight
  }

  isBackground(): boolean {
    return this.isBackground_
  }

  isTaskManagerPage(): boolean {
    return this.isTaskManager_
  }


  addBackgroundListener(key: string, callback: (isBackground: boolean, isTaskManagerPage: boolean) => void) {
    this.listener.set(key, callback)
  }

  removeBackgroundListener(key: string) {
    this.listener.delete(key)
  }

  removeAllBackgroundListener() {
    this.listener.clear()
  }

  register(w: window.WindowStage) {
    if (this.isRegister) {
      return
    }
    this.isRegister = true
    w.on("windowStageEvent", (data: window.WindowStageEventType) => {
      if (data == window.WindowStageEventType.SHOWN || data == window.WindowStageEventType.RESUMED) {
        if (this.isBackground_) {
          this.isBackground_ = false
          this.isTaskManager_ = false
          this.listener.forEach((item) => {
            item(false, false)
          })
        }
      } else if (data == window.WindowStageEventType.HIDDEN || data == window.WindowStageEventType.PAUSED) {
        if (!this.isBackground_) {
          this.isBackground_ = true
          this.isTaskManager_ = data == window.WindowStageEventType.PAUSED
          this.listener.forEach((item) => {
            item(true, data == window.WindowStageEventType.PAUSED)
          })
        }
      }
    })
  }

  unRegister(window?: window.WindowStage) {
    this.isRegister = false
    //此时窗口可能销毁了，可以不用移除监听
    // window?.off("windowStageEvent")
  }
}