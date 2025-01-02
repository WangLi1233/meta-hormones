type callback = () => boolean

export class Lifecycle {
  listener: callback[] = []

  addListener(onBackPress:callback) {
    this.listener.push(onBackPress)
  }

  onBackPress(): boolean {
    const length = this.listener.length
    for (let i = 0; i < length; i++) {
      const result = this.listener[i]()
      if (result) {
        return true
      }
    }
    return false
  }

  clear() {
    this.listener = []
  }
}