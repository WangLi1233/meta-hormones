import promptAction from '@ohos.promptAction'

export class Toast {
  static show(msg: string | number, duration?: number) {
    if (!duration) {
      duration = 1500
    }
    promptAction.showToast({
      message: msg + "",
      duration: duration
    })
  }
}