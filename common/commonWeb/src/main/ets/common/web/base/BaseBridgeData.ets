import { JSMethodData } from "./BaseJSBridgeObject"

export enum JSBridgeCode {
  success = 1,
  fail = 0
}

export class BaseBridgeData {
  public bridgeCode?: number
  public bridgeData?: JSMethodData
  public appMethodName: string = ""
  public jsMethodName: string = ""
  public bridgeFlagData?: Object
  public noFastClick?: boolean
  public clickInterval?: number
}