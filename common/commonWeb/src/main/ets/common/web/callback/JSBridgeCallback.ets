import { BaseBridgeData } from "../base/BaseBridgeData";

export interface JSBridgeCallback{
  onSuccess:(data:Record<string,Object>)=>void|BaseBridgeData
  onFail:(data:Record<string,Object>)=>void|BaseBridgeData
  onCallback:(code:number,data:Record<string,Object>)=>void|BaseBridgeData
}