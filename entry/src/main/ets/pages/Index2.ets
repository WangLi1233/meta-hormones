import { BusinessError } from '@kit.BasicServicesKit';
import { webview } from '@kit.ArkWeb';
import { http } from '@kit.NetworkKit';
import { HttpClient, RcpHttp } from 'the_http';
import image from '@ohos.multimedia.image';
import { CommonModifier, promptAction, UIUtils } from '@kit.ArkUI';
import { TestAttributeModifier } from './TestAttributeModifier';
import { WebComponent } from 'commonweb';
import { test } from './test';

@Entry
@ComponentV2
struct Index {
  wenController: webview.WebviewController = new webview.WebviewController();
  url: string = "https://www.japan-travel.cn/destinations/kanto/tokyo/"
  @Local date: PixelMap | null | undefined = undefined
  @Local attr: CommonModifier = new TestAttributeModifier().backgroundColor("#ff99ff")
  @Local config:test=new test()

  aboutToAppear() {
    this.config.init(this.url,new webview.WebviewController())
    this.config.getAttribute().width(100).height(100)
  }
  build() {
    Column() {
      Row() {
        Image(this.date).width(32).height(32).attributeModifier(UIUtils.makeObserved(this.attr))
        Button("test").onClick(() => {
          (this.attr as TestAttributeModifier).width(64).height(64)
        })
        Button("test2").onClick(() => {
          this.config.getAttribute().height(300).width(300);
        })
        Button("test2").onClick(() => {
          (this.attr as TestAttributeModifier).backgroundColor("#ff1bc676")
        })
        Button("http").onClick(() => {
          let url = "https://www.google.com/favicon.ico"
          http.createHttp().request(url).then((res) => {
            image.createImageSource(res.result as ArrayBuffer).createPixelMap().then((res: image.PixelMap) => {
              this.date = res
            }).catch((err: BusinessError) => {
              console.info("================res==" + JSON.stringify(res))
            });
          }).catch((err: BusinessError) => {
            promptAction.showToast({ message: JSON.stringify(err) })
            console.info("=================err=" + JSON.stringify(err))
          })
        })
        Button("rcp").onClick(() => {
          let url = "https://www.google.com/favicon.ico"
          // let url = "https://fc1tn.baidu.com/it/u=532156564,4053536323&fm=202&mola=new&crop=v1"
          /*http.createHttp().request(url).then((res)=>{
            console.info("================res=="+JSON.stringify(res))
          }).catch((err:BusinessError)=>{
            console.info("=================err="+JSON.stringify(err))

          })*/
          let client = new HttpClient()
          RcpHttp.get(url)
            .setClient(client)
            .request()
            .then((res) => {

              image.createImageSource(res["body"]).createPixelMap().then((res: image.PixelMap) => {
                this.date = res
              }).catch((err: BusinessError) => {

              });
              console.info("================res2==" + res["statusCode"])
            })
            .catch((err: BusinessError) => {
              console.info("=================err2=" + JSON.stringify(err))

            })
        })
      }.margin({top:60})

      Text("日本旅游局").alignSelf(ItemAlign.Center).onClick(() => {
        this.date = undefined
      })
      WebComponent({config:this.config})
    }
    .height('100%')
    .width('100%')
  }

}