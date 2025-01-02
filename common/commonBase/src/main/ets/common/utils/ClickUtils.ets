import { systemDateTime } from "@kit.BasicServicesKit";

export function NoFastClick(noFastClickEvent: (event?: ClickEvent) => void, intervalTime?: number, clickEvent?: (event?: ClickEvent) => void,together?:boolean): (event?: ClickEvent) => void {
  let lastTime = 0
  if (intervalTime == null || intervalTime == undefined || intervalTime < 0) {
    intervalTime = 1000;
  }
  return (event?: ClickEvent) => {
    if(together){
      if (clickEvent) {
        clickEvent(event)
      }
    }
    let nowTime = systemDateTime.getTime(false)
    if (nowTime - lastTime > (intervalTime??1000)) {
      lastTime = nowTime
      noFastClickEvent(event)
    }else{
      if(!together){
        if (clickEvent) {
          clickEvent(event)
        }
      }
    }
  }
}
