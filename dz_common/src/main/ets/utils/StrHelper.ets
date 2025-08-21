import uri from '@ohos.uri'
import { buffer, util } from '@kit.ArkTS'

/**
 * @des 字符串工具类
 * @author ZhangYiChi
 * @date 2024/7/10 19:20
 */
export namespace StrHelper {

  /**
   * @des 判断是否为字符串，且字符串的长度是否大于0，空安全
   * @returns true 为空 ，false 不为空
   * @author ZhangYiChi
   * @date 2024/10/28 10:07
   */
  export function isBlank(value: (Object | null | undefined)): boolean {
    if (value == null || value == undefined) {
      return true
    }
    if (typeof value === 'string' && value.trim().length == 0) {
      return true
    }
    return false
  }

  /**
   * @des 判断是否为字符串，且字符串的长度是否大于0，空安全
   * 如果检测失败，返回默认值
   * @author ZhangYiChi
   * @date 2024/10/28 10:07
   */
  export function isBlankOr<T = Resource | string>(value: (Object | null | undefined), def: T): T {
    if (value == null || value == undefined) {
      return def
    }
    if (typeof value === 'string') {
      if (value.length == 0) {
        return def
      } else {
        return value as T
      }
    }
    return def
  }


  /**
   * @des 判断是否为字符串，且字符串的长度是否大于0，空安全
   * @author ZhangYiChi
   * @date 2024/10/28 10:09
   */
  export function isNotBlank(value?: (Object | null | undefined)): boolean {
    return !isBlank(value)
  }

  export function isBlanks(...values: (Object | null | undefined)[]): boolean {
    if (values == null || values == undefined) {
      return true
    }

    for (let value of values) {
      if (StrHelper.isBlank(value)) {
        return true
      }
    }
    return false
  }

  export function isNotBlanks(...values: (Object | null | undefined)[]): boolean {
    return !isBlanks(...values)
  }

  /**
   * 拼接 url 和参数
   */
  export function queryString(url?: string, query?: Object): string {
    if (!url) {
      return ""
    }
    if (!query) {
      return url
    }
    let str: string[] = []
    if (query instanceof Map) {
      query.forEach((value: string, key: string) => {
        str.push(key + '=' + value)
      })
    } else {
      Object.entries(query).forEach((item: Object[]) => {
        str.push(item[0] + '=' + item[1])
      })
    }
    if (str.length <= 0) {
      return url
    }

    let paramStr = str.join('&')
    let index = url.indexOf("?")
    if (index > 0) {
      return `${url}&${paramStr}`
    } else {
      return `${url}?${paramStr}`
    }
  }

  export function getQuery(url?: string): Map<string, string> {
    if (url) {
      let uriX = new uri.URI(url)
      let params: Map<string, string> = new Map
      if (uriX.query) {
        uriX.query.split('&').forEach((value: string) => {
          let param: string[] = value.split('=')
          params.set(param[0], param[1])
        })
      }
      return params
    }
    return new Map()
  }

  /**
   *  获取url的参数，按对象返回
   * @param url
   * @returns
   */
  export function urlQuery(url?: string | uri.URI): Record<string, string> {
    let params: Record<string, string> = {}
    if (url) {
      let uriX: uri.URI
      if (typeof url == 'string') {
        uriX = new uri.URI(url)
      } else {
        uriX = url
      }
      if (uriX.query) {
        uriX.query.split('&').forEach((value: string) => {
          let equalParams: string[] = value.split('=')
          if (equalParams.length > 1) {
            params[equalParams[0]] = equalParams[1]
          }
        })
      }
    }
    return params
  }


  export function containsDomain(str: string) {
    let pointIndex = str.indexOf('.')
    let lineIndex = str.indexOf('/', pointIndex)
    if (pointIndex > 0 && lineIndex > pointIndex) {
      return true
    }
    return false
  }


  /**
   * 拼接字符串，并使用split分割
   * 会自动忽略空的字符串
   * @param split
   * @param values
   */
  export function concat(split: string, values: (string | null | undefined)[]) {
    let preExist: boolean = false
    let result: string = ""
    values.forEach((value: (string | null | undefined)) => {
      if (isBlank(value)) {
        // preExist = false
      } else {
        if (preExist) {
          result += split
          result += value
        } else {
          result += value
        }
        preExist = true
      }
    })
    return result
  }


  /**
   * 格式化字符串
   * @param source
   * @param defaultValue
   * @returns
   */
  export function toStr(source: string | null | undefined, defaultValue = "") {
    if (source == null || source == undefined) {
      return defaultValue;
    }
    return String(source);
  }


  /**
   * 替换字符串中匹配的正则为给定的字符串
   * @param str   待替换的字符串
   * @param pattern  要匹配的内容正则或字符串
   * @param replacement 替换的内容
   * @returns 返回替换后的字符串
   */
  export function replace(str: string = '', pattern: RegExp | string, replacement: string): string {
    return str.replace(pattern, replacement);
  }


  /**
   * 检查字符串是否以给定的字符串开头
   * @param string 要检索的字符串
   * @param target 要检索字符
   * @param position 检索的位置
   * @returns 如果字符串以字符串开头，那么返回 true，否则返回 false
   */
  export function startsWith(string: string = '', target: string, position: number = 0): boolean {
    return string.startsWith(target, position);
  }


  /**
   * 检查字符串是否以给定的字符串结尾
   * @param str 要检索的字符串
   * @param target 要检索字符
   * @param position 检索的位置
   * @returns 如果字符串以字符串结尾，那么返回 true，否则返回 false
   */
  export function endsWith(str: string = '', target: string, position: number = str.length): boolean {
    return str.endsWith(target, position);
  }


  /**
   * 将字符串重复指定次数
   * @param str  要重复的字符串
   * @param n  重复的次数
   * @returns
   */
  export function repeat(str: string = '', n: number = 1): string {
    return str.repeat(n);
  }


  /**
   * 转换整个字符串的字符为小写
   * @param str 要转换的字符串
   * @returns 返回小写的字符串
   */
  export function toLower(str: string = ''): string {
    return str.toLowerCase();
  }


  /**
   * 转换整个字符串的字符为大写
   * @param str 要转换的字符串
   * @returns 返回小写的字符串
   */
  export function toUpper(str: string = ''): string {
    return str.toUpperCase();
  }


  /**
   * 转换字符串首字母为大写，剩下为小写
   * @param str 待转换的字符串
   * @returns 转换后的
   */
  export function capitalize(str: string = ''): string {
    if (!str) {
      return '';
    }
    const firstChar = str.charAt(0).toUpperCase();
    const restChars = str.slice(1).toLowerCase();
    return firstChar + restChars;
  }


  /**
   * 判断两个传入的数值或者是字符串是否相等
   * @param source
   * @param target
   * @returns
   */
  export function equal(source: string | number | undefined, target: string | number | undefined): boolean {
    if (!source || !target) {
      return false
    }
    return source === target;
  }

  /**
   * 判断两个传入的数值或者是字符串是否不相等
   * @param source
   * @param target
   * @returns
   */
  export function notEqual(source: string | number | undefined, target: string | number | undefined): boolean {
    return !StrHelper.equal(source, target);
  }


  /**
   * 字符串转Uint8Array
   * @param src 字符串
   * @returns Uint8Array
   */
  export function strToUint8Array(src: string, encoding: buffer.BufferEncoding = 'utf-8'): Uint8Array {
    let textEncoder = new util.TextEncoder(encoding);
    let result = textEncoder.encodeInto(src);
    return result;
  }

  /**
   * Uint8Array转字符串
   * @param src Uint8Array
   * @returns 字符串
   */
  export function unit8ArrayToStr(src: Uint8Array, encoding: buffer.BufferEncoding = 'utf-8'): string {
    let textDecoder = util.TextDecoder.create(encoding, { ignoreBOM: true })
    let result = textDecoder.decodeWithStream(src, { stream: true });
    return result;
  }

  /**
   * 字符串转ArrayBuffer
   * @param str
   * @returns
   */
  export function strToBuffer(src: string, encoding: buffer.BufferEncoding = 'utf-8'): ArrayBuffer {
    let buf = buffer.from(src, encoding);
    return buf.buffer
  }

  /**
   * ArrayBuffer转字符串
   * @param str
   * @returns
   */
  export function bufferToStr(src: ArrayBuffer, encoding: buffer.BufferEncoding = 'utf-8'): string {
    let buf = buffer.from(src);
    let result = buf.toString(encoding);
    return result;
  }


  /**
   * ArrayBuffer转Uint8Array
   * @param str
   * @returns
   */
  export function bufferToUint8Array(src: ArrayBuffer): Uint8Array {
    return new Uint8Array(src)
  }

  /**
   * Uint8Array转ArrayBuffer
   * @param str
   * @returns
   */
  export function unit8ArrayToBuffer(src: Uint8Array): ArrayBuffer {
    return buffer.from(src).buffer;
  }

  export function getResSync(resoure: Resource) {
    return getContext().resourceManager.getStringSync(resoure.id)
  }

  export function getRes(resoure: Resource) {
    return getContext().resourceManager.getStringValue(resoure)
  }
}



