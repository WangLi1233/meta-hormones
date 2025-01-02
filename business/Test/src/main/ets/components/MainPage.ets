import { RcpHttp } from "the_http";
import { BusinessError } from "@kit.BasicServicesKit";

@Component
export struct MainPage {
  @State message: string = 'Hello World';

  build() {
    Row() {
      Column() {
        Text(this.message)
          .fontSize(50)
          .fontWeight(FontWeight.Bold).onClick(()=>{
            RcpHttp.get("").request().then((res)=>{
              // let data:rcp.Response=res

            }).catch((err:BusinessError)=>{

            })
        })
      }
      .width('100%')
    }
    .height('100%')
  }
}
