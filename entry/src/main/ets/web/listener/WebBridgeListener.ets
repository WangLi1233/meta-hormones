export interface WebBridgeListener{
  callback:(type:WebBridgeType,data:Object)=>void
}
export enum  WebBridgeType{
   showNetwork=1
}