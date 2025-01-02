import { JSON } from "@kit.ArkTS"

export class BaseJSBridgeObject {
  public jsBridgeMethod(data:Record<string,Object>) {

  }
  public asyncJsBridgeMethod(data:Record<string,Object>) {
    try {
      let paramData: Record<string, Object> = {}
      if (typeof data === "string") {
        paramData = JSON.parse(data) as Record<string, Object>
      } else {
        paramData = data as Record<string, Object>
      }
    } catch (err) {

    }
  }

  public bridgeMethod(data:Record<string,Object>){

  }
  public asyncBridgeMethod(data:Record<string,Object>){

  }
}