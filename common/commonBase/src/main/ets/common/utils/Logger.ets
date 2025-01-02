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

export class Logger {
  private static HORIZONTAL_LINE = '│';
  private static DIVIDER =
    "----------------------------------------------------------------------------------------------------------------";
  private static TOP_BORDER =
    "┌────────────────────────────────────────────────────────────────────────────────────────────────────────────────";
  private static BOTTOM_BORDER =
    "└────────────────────────────────────────────────────────────────────────────────────────────────────────────────";

  static info(tag: string, ...content: Object[]) {
    Logger.preLogContent(LogLevel.INFO, tag, false, ...content)
  }

  static debug(tag: string, ...content: Object[]) {
    Logger.preLogContent(LogLevel.DEBUG, tag, false, ...content)
  }

  static warn(tag: string, ...content: Object[]) {
    Logger.preLogContent(LogLevel.WARN, tag, false, ...content)
  }

  static error(tag: string, ...content: Object[]) {
    Logger.preLogContent(LogLevel.ERROR, tag, false, ...content)
  }

  static fatal(tag: string, ...content: Object[]) {
    Logger.preLogContent(LogLevel.FATAL, tag, false, ...content)
  }

  static infoForce(tag: string, ...content: Object[]) {
    Logger.preLogContent(LogLevel.INFO, tag, true, ...content)
  }

  static errorForce(tag: string, ...content: Object[]) {
    Logger.preLogContent(LogLevel.ERROR, tag, true, ...content)
  }


  /*******************************************************************************/
  public static printLength = 800;
  public static isPrint = true
  public static baseTag = "ZenHotel_"
  public static ignoreCount = 2
  public static showErrorStack = true

  /*******************************************************************************/

  private static preLogContent(level: LogLevel, tag: string, forceLog: boolean, ...content: Object[]) {
    if (!forceLog && !Logger.isPrint) {
      return
    }
    if (Logger.baseTag) {
      tag = Logger.baseTag + tag
    }
    if (content == undefined || content == null) {
      Logger.print(level, tag, Logger.TOP_BORDER)
      Logger.print(level, tag, Logger.HORIZONTAL_LINE + "")
      Logger.print(level, tag, Logger.BOTTOM_BORDER)
      return
    }
    /*let length = content.length
    if (length <= Logger.printLength) {
      Logger.logContent(level,tag, Logger.TOP_BORDER)
      Logger.logContent(level,tag, Logger.DIVIDER+content)
      Logger.logContent(level,tag, Logger.BOTTOM_BORDER)
      return
    }*/
    let typeStr = ""

    Logger.print(level, tag, Logger.TOP_BORDER)

    if (Logger.showErrorStack) {
      if (level == LogLevel.ERROR) {
        try {
          throw new Error();
        } catch (e) {
          let stackStr: string[] = e.stack.split("\n")
          let size = stackStr.length
          let stackContent: string = ""
          // let count: number = 0
          let ignoreCount=Logger.ignoreCount
          if(ignoreCount>=size){
            ignoreCount=0
          }
          for (let i = ignoreCount; i < size; i++) {
            let item: string = stackStr[i]
            if (item.indexOf(".ets") >= 0 || item.indexOf(".ts") >= 0) {
              // count++
              if(stackContent){
                stackContent = item +"\n"+ stackContent
              }else{
                stackContent = item
              }
            }
          }
          Logger.logContent(level, tag, stackContent)
          Logger.logContent(level, tag, Logger.DIVIDER)
        }
      }
    }

    const length = content.length
    for (let i = 0; i < length; i++) {
      const value = content[i]
      if (value instanceof Map || value instanceof HashMap) {
        Logger.logContent(level, tag, JSON.stringify(DataUtils.mapToRecord(value)))
      } else if (typeof value == "string") {
        Logger.logContent(level, tag, value)
      } else {
        try {
          Logger.logContent(level, tag, JSON.stringify(value))
        } catch (err) {
          Logger.logContent(LogLevel.ERROR, tag, JSON.stringify(err))
        }
      }
      if (i != length - 1) {
        Logger.logContent(level, tag, Logger.DIVIDER)
      }
    }
    Logger.print(level, tag, Logger.BOTTOM_BORDER)
  }

  private static logContent(level: LogLevel, tag: string, content: string) {
    let split: string[] = content.split("\n")
    split.forEach((value) => {
      let length = value.length
      if (length <= Logger.printLength) {
        Logger.print(level, tag, Logger.HORIZONTAL_LINE + value)
        return
      }
      for (let i = 0; i < length; i += Logger.printLength) {
        Logger.print(level, tag,
          Logger.HORIZONTAL_LINE + value.slice(i, i + Math.min(length - i, Logger.printLength)))
      }
    })
  }

  public static print(level: LogLevel, tag: string, content: string) {
    if (!level) {
      level = LogLevel.INFO
    }
    if (level == LogLevel.INFO) {
      hilog.info(0x0, tag, '%{public}s', content);
    } else if (level == LogLevel.ERROR) {
      hilog.error(0x0, tag, '%{public}s', content);
    } else if (level == LogLevel.DEBUG) {
      hilog.debug(0x0, tag, '%{public}s', content);
    } else if (level == LogLevel.WARN) {
      hilog.warn(0x0, tag, '%{public}s', content);
    } else if (level == LogLevel.FATAL) {
      hilog.fatal(0x0, tag, '%{public}s', content);
    }
  }
}