import hilog from '@ohos.hilog';
import { HashMap } from '@kit.ArkTS';
import { DataUtils } from './DataUtils';
import { Level } from '@ohos/hypium';

enum LogLevel {
  INFO,
  DEBUG,
  WARN,
  ERROR,
  FATAL
}

export class LogUtil {
  private static HORIZONTAL_LINE = '│';
  private static DIVIDER =
    "----------------------------------------------------------------------------------------------------------------";
  private static TOP_BORDER =
    "┌────────────────────────────────────────────────────────────────────────────────────────────────────────────────";
  private static BOTTOM_BORDER =
    "└────────────────────────────────────────────────────────────────────────────────────────────────────────────────";

  static i(tag: string, ...content: Object[]) {
    LogUtil.preLogContent(LogLevel.INFO, tag, false, ...content)
  }

  static d(tag: string, ...content: Object[]) {
    LogUtil.preLogContent(LogLevel.DEBUG, tag, false, ...content)
  }

  static w(tag: string, ...content: Object[]) {
    LogUtil.preLogContent(LogLevel.WARN, tag, false, ...content)
  }

  static e(tag: string, ...content: Object[]) {
    LogUtil.preLogContent(LogLevel.ERROR, tag, false, ...content)
  }

  static f(tag: string, ...content: Object[]) {
    LogUtil.preLogContent(LogLevel.FATAL, tag, false, ...content)
  }

  static infoForce(tag: string, ...content: Object[]) {
    LogUtil.preLogContent(LogLevel.INFO, tag, true, ...content)
  }

  static errorForce(tag: string, ...content: Object[]) {
    LogUtil.preLogContent(LogLevel.ERROR, tag, true, ...content)
  }


  /*******************************************************************************/
  public static printLength = 800;
  public static isPrint = true
  public static ignoreCount = 2
  public static showErrorStack = true

  /*******************************************************************************/

  private static preLogContent(level: LogLevel, tag: string, forceLog: boolean, ...content: Object[]) {
    if (!forceLog && !LogUtil.isPrint) {
      return
    }
    if (content == undefined || content == null) {
      LogUtil.print(level, tag, LogUtil.TOP_BORDER)
      LogUtil.print(level, tag, LogUtil.HORIZONTAL_LINE + "")
      LogUtil.print(level, tag, LogUtil.BOTTOM_BORDER)
      return
    }
    /*let length = content.length
    if (length <= LogUtil.printLength) {
      LogUtil.logContent(level,tag, LogUtil.TOP_BORDER)
      LogUtil.logContent(level,tag, LogUtil.DIVIDER+content)
      LogUtil.logContent(level,tag, LogUtil.BOTTOM_BORDER)
      return
    }*/
    let typeStr = ""

    LogUtil.print(level, tag, LogUtil.TOP_BORDER)

    if (LogUtil.showErrorStack) {
      if (level == LogLevel.ERROR) {
        try {
          throw new Error();
        } catch (e) {
          let stackStr: string[] = e.stack.split("\n")
          let size = stackStr.length
          let stackContent: string = ""
          // let count: number = 0
          let ignoreCount = LogUtil.ignoreCount
          if (ignoreCount >= size) {
            ignoreCount = 0
          }
          for (let i = ignoreCount; i < size; i++) {
            let item: string = stackStr[i]
            if (item.indexOf(".ets") >= 0 || item.indexOf(".ts") >= 0) {
              // count++
              if (stackContent) {
                stackContent = item + "\n" + stackContent
              } else {
                stackContent = item
              }
            }
          }
          LogUtil.logContent(level, tag, stackContent)
          LogUtil.logContent(level, tag, LogUtil.DIVIDER)
        }
      }
    }

    const length = content.length
    for (let i = 0; i < length; i++) {
      const value = content[i]
      if (value instanceof Map || value instanceof HashMap) {
        LogUtil.logContent(level, tag, JSON.stringify(DataUtils.mapToRecord(value)))
      } else if (typeof value == "string") {
        LogUtil.logContent(level, tag, value)
      } else {
        try {
          LogUtil.logContent(level, tag, JSON.stringify(value))
        } catch (err) {
          LogUtil.logContent(LogLevel.ERROR, tag, JSON.stringify(err))
        }
      }
      if (i != length - 1) {
        LogUtil.logContent(level, tag, LogUtil.DIVIDER)
      }
    }
    LogUtil.print(level, tag, LogUtil.BOTTOM_BORDER)
  }

  private static logContent(level: LogLevel, tag: string, content: string) {
    let split: string[] = content.split("\n")
    split.forEach((value) => {
      let length = value.length
      if (length <= LogUtil.printLength) {
        LogUtil.print(level, tag, LogUtil.HORIZONTAL_LINE + value)
        return
      }
      for (let i = 0; i < length; i += LogUtil.printLength) {
        LogUtil.print(level, tag,
          LogUtil.HORIZONTAL_LINE + value.slice(i, i + Math.min(length - i, LogUtil.printLength)))
      }
    })
  }

  public static print(level: LogLevel, tag: string, content: string) {
    let SDK_TAG = `ZSDK_`
    if (!level) {
      level = LogLevel.INFO
    }
    if (level == LogLevel.INFO) {
      hilog.info(0x0, SDK_TAG, '%{public}s',`${tag}:${content}` );
    } else if (level == LogLevel.ERROR) {
      hilog.error(0x0, SDK_TAG, '%{public}s',`${tag}:${content}`);
    } else if (level == LogLevel.DEBUG) {
      hilog.debug(0x0, SDK_TAG, '%{public}s',`${tag}:${content}`);
    } else if (level == LogLevel.WARN) {
      hilog.warn(0x0, SDK_TAG, '%{public}s',`${tag}:${content}`);
    } else if (level == LogLevel.FATAL) {
      hilog.fatal(0x0, SDK_TAG, '%{public}s',`${tag}:${content}`);
    }
  }
}