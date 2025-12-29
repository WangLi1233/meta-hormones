import dataPreferences from '@ohos.data.preferences';
import { LogUtil } from './LogUtil';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG = 'SPUtils'
type ValueType = number | string | boolean | Array<number> | Array<string> | Array<boolean> | Uint8Array | Object
  | bigint;

export class SPUtils {
  public static context: Context
  private static preferencesName: string = "AtomicLuShu16"

  public static isInit(): boolean {
    return !!SPUtils.context
  }

  public static setContext(ctx: Context) {
    SPUtils.context = ctx
  }

  public static setPreferencesName(name: string) {
    SPUtils.preferencesName = name
  }

  static putNumber(key: string, value: number, spName?: string) {
    SPUtils.put(key, value, spName)
  }

  static putString(key: string, value: string, spName?: string) {
    SPUtils.put(key, value, spName)
  }

  static putBoolean(key: string, value: boolean, spName?: string) {
    SPUtils.put(key, value, spName)
  }

  static putNumberArray(key: string, value: Array<Number>, spName?: string) {
    SPUtils.put(key, value, spName)
  }

  static putStringArray(key: string, value: Array<string>, spName?: string) {
    SPUtils.put(key, value, spName)
  }

  static putBooleanArray(key: string, value: Array<boolean>, spName?: string) {
    SPUtils.put(key, value, spName)
  }

  static putUint8Array(key: string, value: Uint8Array, spName?: string) {
    SPUtils.put(key, value, spName)
  }

  static putObject(key: string, value: Object, spName?: string) {
    SPUtils.put(key, value, spName)
  }

  static putBigInt(key: string, value: bigint, spName?: string) {
    SPUtils.put(key, value, spName)
  }

  static put(key: string, value: ValueType, spName?: string) {
    if (!key) {
      return
    }
    try {
      const sp = dataPreferences.getPreferencesSync(SPUtils.getCtx(), { name: SPUtils.getSpName(spName) })
      sp.putSync(key, value)
      sp.flushSync()
    } catch (err) {
      const error = err as BusinessError
      LogUtil.e(TAG, 'put key:' + key + ",errorCode:" + error?.code + ",message:" + error?.message)
    }
  }

  static get(key: string, def: ValueType, spName?: string): ValueType {
    if (!key) {
      const type = typeof def
      if (type === 'string') {
        return ''
      } else if (type === 'number') {
        return 0
      } else if (type === 'bigint') {
        return 0
      } else if (Array.isArray(def)) {
        return []
      } else if (def instanceof Uint8Array) {
        return new Uint8Array()
      }
      return ''
    }
    try {
      const sp = dataPreferences.getPreferencesSync(SPUtils.getCtx(), { name: SPUtils.getSpName(spName) })
      return sp.getSync(key, def) as ValueType
    } catch (err) {
      const error = err as BusinessError
      LogUtil.e(TAG, 'get key:' + key + ",errorCode:" + error?.code + ",message:" + error?.message)
      return def
    }
  }

  static getString(key: string, def: string, spName?: string): string {
    return SPUtils.get(key, def, spName) as string
  }

  static getStringArray(key: string, def: Array<string>, spName?: string): Array<string> {
    return SPUtils.get(key, def, spName) as Array<string>
  }

  static getNumber(key: string, def: number, spName?: string): number {
    return SPUtils.get(key, def, spName) as number
  }

  static getNumberArray(key: string, def: Array<number>, spName?: string): Array<number> {
    return SPUtils.get(key, def, spName) as Array<number>
  }

  static getBoolean(key: string, def: boolean, spName?: string): boolean {
    return SPUtils.get(key, def, spName) as boolean

  }

  static getBooleanArray(key: string, def: Array<boolean>, spName?: string): Array<boolean> {
    return SPUtils.get(key, def, spName) as Array<boolean>
  }

  static getUint8Array(key: string, def: Uint8Array, spName?: string): Uint8Array {
    return SPUtils.get(key, def, spName) as Uint8Array
  }

  static getObject<T>(key: string, def: T, spName?: string): T {
    return SPUtils.get(key, def as Object, spName) as T
  }

  static getBigInt(key: string, def: bigint, spName?: string): bigint {
    return SPUtils.get(key, def, spName) as bigint
  }

  static deleteKey(key: string, spName?: string) {
    if (!key) {
      return
    }
    try {
      const sp = dataPreferences.getPreferencesSync(SPUtils.getCtx(), { name: SPUtils.getSpName(spName) })
      sp.deleteSync(key)
      sp.flush()
    } catch (err) {
      const error = err as BusinessError
      LogUtil.e(TAG, 'deleteKey key:' + key + ",errorCode:" + error?.code + ",message:" + error?.message)
    }
  }

  static hasKey(key: string, spName?: string): boolean {
    if (!key) {
      return false
    }
    try {
      const sp = dataPreferences.getPreferencesSync(SPUtils.getCtx(), { name: SPUtils.getSpName(spName) })
      return sp.hasSync(key)
    } catch (err) {
      const error = err as BusinessError
      LogUtil.e(TAG, 'hasKey key:' + key + ",errorCode:" + error?.code + ",message:" + error?.message)
      return false
    }
  }

  static getAll(spName?: string): Record<string, Object> {
    try {
      const sp = dataPreferences.getPreferencesSync(SPUtils.getCtx(), { name: SPUtils.getSpName(spName) })
      return sp.getAllSync() as Record<string, Object>
    } catch (err) {
      const error = err as BusinessError
      LogUtil.e(TAG, 'getAll name:' + spName + ",errorCode:" + error?.code + ",message:" + error?.message)
      return {}
    }
  }

  static deletePreference(spName?: string, result?: (deleteSuccess: boolean) => void) {
    if (!spName) {
      spName = SPUtils.preferencesName
    }
    try {
      dataPreferences.deletePreferences(SPUtils.getCtx(), spName, (err) => {
        if (err) {
          const error = err as BusinessError
          LogUtil.e(TAG, 'deletePreference name:' + spName + ",errorCode:" + error?.code + ",message:" + error?.message)
          result?.(false)
          return;
        }
        result?.(true)
      })
    } catch (err) {
      const error = err as BusinessError
      LogUtil.e(TAG, 'deletePreference name:' + spName + ",errorCode:" + error?.code + ",message:" + error?.message)
      result?.(false)
    }
  }

  static removePreferencesFromCacheSync(spName?: string) {
    dataPreferences.removePreferencesFromCacheSync(SPUtils.getCtx(), SPUtils.getSpName(spName))
  }

  private static getCtx(): Context {
    if (SPUtils.context) {
      return SPUtils.context
    }

    return getContext().getApplicationContext()
  }

  private static getSpName(spName?: string): string {
    if (!spName) {
      spName = SPUtils.preferencesName
    }
    return spName
  }
}