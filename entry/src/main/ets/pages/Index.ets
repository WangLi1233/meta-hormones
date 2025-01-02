import { Lifecycle } from '../utils/Lifecycle';
import { WebLayout } from '../view/WebLayout';

@Entry
@ComponentV2
struct Index {
  @Local listener: Lifecycle = new Lifecycle()

  build() {
    Stack() {
      WebLayout({ listener: this.listener }).width("100%").height("100%")
    }
    .height('100%')
    .width('100%')
  }

  onBackPress(): boolean | void {
    return this.listener.onBackPress()
  }
}