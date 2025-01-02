import hilog from '@ohos.hilog';
import { HashMap } from '@kit.ArkTS';

enum LogLevel {
  INFO,
  DEBUG,
  WARN,
  ERROR,
  FATAL
}

export default class Logger {
  private static HORIZONTAL_LINE = '│';
  private static DIVIDER = "─────────────────────────────────────────────────────────────────────────────────────────────────────────────────";
  private static TOP_BORDER = "┌────────────────────────────────────────────────────────────────────────────────────────────────────────────────";
  private static BOTTOM_BORDER = "└────────────────────────────────────────────────────────────────────────────────────────────────────────────────";
  static info(tag: string, ...content: Object[]) {
    Logger.preLogContent(LogLevel.INFO, tag, false, content)
  }

  static debug(tag: string, ...content: Object[]) {
    Logger.preLogContent(LogLevel.DEBUG, tag, false, content)
  }

  static warn(tag: string, ...content: Object[]) {
    Logger.preLogContent(LogLevel.WARN, tag, false, content)
  }

  static error(tag: string, ...content: Object[]) {
    Logger.preLogContent(LogLevel.ERROR, tag, false, content)
  }

  static fatal(tag: string, ...content: Object[]) {
    Logger.preLogContent(LogLevel.FATAL, tag, false, content)
  }

  static infoForce(tag: string, ...content: Object[]) {
    Logger.preLogContent(LogLevel.INFO, tag, true, content)
  }

  static errorForce(tag: string, ...content: Object[]) {
    Logger.preLogContent(LogLevel.ERROR, tag, true, content)
  }


  /*******************************************************************************/
  public static printLength = 800;
  public static isPrint = true
  public static baseTag = "testTag_"

  /*******************************************************************************/

  private static preLogContent(level: LogLevel, tag: string, forceLog: boolean, ...content: Object[]) {
    if (!forceLog && !Logger.isPrint) {
      return
    }
    /*    if (content == null || content == undefined) {
          content=""
        }
        if (content == null) {
          content = "null"
        }
        if (content == undefined) {
          content = "undefined"
        }*/
    if (Logger.baseTag) {
      tag = Logger.baseTag + tag
    }
    if(content==undefined||content==null){
      Logger.logContent(level,tag, Logger.TOP_BORDER)
      Logger.logContent(level,tag, Logger.DIVIDER+"")
      Logger.logContent(level,tag, Logger.BOTTOM_BORDER)
      return
    }
    /*let length = content.length
    if (length <= Logger.printLength) {
      Logger.logContent(level,tag, Logger.TOP_BORDER)
      Logger.logContent(level,tag, Logger.DIVIDER+content)
      Logger.logContent(level,tag, Logger.BOTTOM_BORDER)
      return
    }*/
    let typeStr=""
    content.forEach((value)=>{
      if(value instanceof Map){
        value.forEach(()=>{

        })
      }else if(value instanceof HashMap){

      }else{

      }
      typeStr=typeof value
      if(typeStr=="string"){

      }else if(true){

      }
    })
    /*let split: string[] = content.split("\n")
    split.forEach((value) => {
      for (let i = 0; i < length; i += Logger.printLength) {
        Logger.logContent(level,tag, value.slice(i, i + Math.min(length - i, Logger.printLength)))
      }
    })*/

  }

  private static logContent(level: LogLevel,tag: string, content: string) {
    let split: string[] = content.split("\n")
    split.forEach((value) => {
      Logger.print(level,tag, value)
    })
  }

  public static print(level: LogLevel,tag: string, content: string) {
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