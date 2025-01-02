export class Timer {
  private timeoutID: number = -1
  private intervalID: number = -1

  static newInstance() {
    return new Timer()
  }

  public start(handler: Function | string, delay?: number, ...args: Object[]): number {
    if (this.timeoutID != -1) {
      this.stop()
    }
    this.timeoutID = setTimeout(handler, delay, ...args)
    return this.timeoutID
  }

  public stop() {
    if (this.timeoutID != -1) {
      clearTimeout(this.timeoutID)
      this.timeoutID = -1
    }
  }

  public startInterval(handler: Function | string, interval: number, ...args: Object[]): number {
    if (this.intervalID != -1) {
      this.stopInterval()
    }
    this.intervalID = setInterval(handler, interval, ...args)
    return this.intervalID
  }

  private intervalDelayId = -1

  public startIntervalV2(handler: Function, delay: number, interval: number, ...args: Object[]) {
    if (this.intervalDelayId != -1) {
      clearTimeout(this.intervalDelayId)
      this.intervalDelayId = -1
    }
    if (this.intervalID != -1) {
      this.stopInterval()
    }
    if (delay <= 0) {
      handler(...args)
      this.intervalID = setInterval(handler, interval, ...args)
    } else {
      this.intervalDelayId = setTimeout(() => {
        handler(...args)
        this.intervalID = setInterval(handler, interval, ...args)
      }, delay)
    }
  }

  public stopInterval() {
    if (this.intervalDelayId != -1) {
      clearTimeout(this.intervalDelayId)
      this.intervalDelayId = -1
    }
    if (this.intervalID != -1) {
      clearInterval(this.intervalID)
      this.intervalID = -1
    }
  }

  public stopAll() {
    this.stop()
    this.stopInterval()
  }
}