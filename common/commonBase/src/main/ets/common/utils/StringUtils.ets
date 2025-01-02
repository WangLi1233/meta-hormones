export class StringUtils {
  public static isEmpty(obj?: Object | undefined | null): boolean {
    if (obj == undefined || obj == null) {
      return true
    }
    if (typeof obj == "string" && !obj) {
      return true
    }
    return false
  }

  public static notEmpty(obj?: Object | undefined | null): boolean {
    return !StringUtils.isEmpty(obj)
  }
}