import { BaseBridgeData } from "../base/BaseBridgeData";
import { JSMethodData } from "../base/BaseJSBridgeObject";

export interface JSBridgeCallback{
  onSuccess:(data:JSMethodData)=>void|BaseBridgeData
  onFail:(data:JSMethodData)=>void|BaseBridgeData
  onCallback:(code:number,data:JSMethodData)=>void|BaseBridgeData
}