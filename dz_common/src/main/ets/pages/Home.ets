import { HMRouter } from '@hadss/hmrouter';

@HMRouter({ pageUrl: "page/home", singleton: true })
@ComponentV2
export struct Home {
  build() {
    Column() {

    }
    .width("100%")
    .height("100%")
    .backgroundColor(Color.Yellow)
  }
}