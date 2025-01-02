import { HashMap } from "@kit.ArkTS"

export class DataUtils {
  public static mapToRecord(map: Map<string, Object> | HashMap<string, Object>): Record<string, Object> {
    if (!map) {
      return {}
    }
    const result: Record<string, Object> = {}
    if (map instanceof Map) {
      map.forEach((value, key) => {
        if (key == undefined || key == null) {
          return
        }
        if (value instanceof Map || value instanceof HashMap) {
          result[key] = DataUtils.mapToRecord(value)
        } else {
          result[key] = value
        }
      })
    } else if (map instanceof HashMap) {
      map.forEach((value, key) => {
        if (key == undefined || key == null||value == undefined || value == null) {
          return
        }
        if (value instanceof Map || value instanceof HashMap) {
          result[key] = DataUtils.mapToRecord(value)
        } else {
          result[key] = value
        }
      })
    }
    return result
  }
}