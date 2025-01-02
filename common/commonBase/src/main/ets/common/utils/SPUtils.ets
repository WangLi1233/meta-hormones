import dataPreferences from '@ohos.data.preferences';


type ValueType = number | string | boolean | Array<number> | Array<string> | Array<boolean> | Uint8Array | object
  | bigint;

export class SPUtils {
  private static preferencesName: string = "preferencesFile"
  public static appContext: Context

  public static isInit(): boolean {
    return !!SPUtils.appContext
  }

  public static setContext(ctx: Context) {
    SPUtils.appContext = ctx.getApplicationContext()
  }

  public static setPreferencesName(name: string) {
    SPUtils.preferencesName = name
  }

  private static getCtx(): Context {
    if (SPUtils.appContext) {
      return SPUtils.appContext
    }
    return getContext().getApplicationContext()
  }

  private static getSpName(spName?: string): string {
    if (!spName) {
      spName = SPUtils.preferencesName
    }
    return spName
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

  static putObject(key: string, value: object, spName?: string) {
    SPUtils.put(key, value, spName)
  }

  static putBigInt(key: string, value: bigint, spName?: string) {
    SPUtils.put(key, value, spName)
  }

  static put(key: string, value: ValueType, spName?: string) {
    if (!key) {
      return
    }
    const sp = dataPreferences.getPreferencesSync(SPUtils.getCtx(), { name: SPUtils.getSpName(spName) })
    sp.putSync(key, value)
    sp.flush()
  }

  static get(key: string, def: ValueType, spName?: string): ValueType {
    if (!key) {
      return ""
    }
    const sp = dataPreferences.getPreferencesSync(SPUtils.getCtx(), { name: SPUtils.getSpName(spName) })
    return sp.getSync(key, def) as ValueType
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

  static getObject(key: string, def: Object, spName?: string): Object {
    return SPUtils.get(key, def, spName) as Object
  }

  static getBigInt(key: string, def: bigint, spName?: string): bigint {
    return SPUtils.get(key, def, spName) as bigint
  }

  static deleteKey(key: string, spName?: string) {
    if (!key) {
      return
    }
    const sp = dataPreferences.getPreferencesSync(SPUtils.getCtx(), { name: SPUtils.getSpName(spName) })
    sp.deleteSync(key)
    sp.flush()
  }

  static hasKey(key: string, spName?: string): boolean {
    if (!key) {
      return false
    }
    const sp = dataPreferences.getPreferencesSync(SPUtils.getCtx(), { name: SPUtils.getSpName(spName) })
    return sp.hasSync(key)
  }

  static getAll(spName?: string): Record<string, Object> {
    const sp = dataPreferences.getPreferencesSync(SPUtils.getCtx(), { name: SPUtils.getSpName(spName) })
    return sp.getAllSync() as Record<string, Object>
  }

  static deletePreference(spName?: string, result?: (deleteSuccess: boolean) => void) {
    if (!spName) {
      spName = SPUtils.preferencesName
    }
    try {
      dataPreferences.deletePreferences(SPUtils.getCtx(), spName, (err) => {
        if (err) {
          result?.(false)
          return;
        }
        result?.(true)
      })
    } catch (err) {
      result?.(false)
    }
  }
}