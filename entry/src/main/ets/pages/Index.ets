import { CommonModifier } from "@kit.ArkUI"

export class MyModifier extends CommonModifier {

  public getModifier():CommonModifier{
    return this
  }

  public setGroup1() : void {
    this.width(50)
    this.height(50)
    this.borderStyle(BorderStyle.Dotted)
    this.borderWidth(8)
  }

  public setGroup2() : void {
    this.width(100)
    this.height(100)
    this.borderStyle(BorderStyle.Dashed)
    this.borderWidth(8)
  }
}

@Component
struct MyImage1 {
  @Link modifier : MyModifier

  build(){
    Image($r("app.media.startIcon")).attributeModifier(this.modifier as MyModifier)
  }
}

@Entry
@Component
struct Index {
  @State myModifier: MyModifier = new MyModifier()
  index : number = 0;
  aboutToAppear(): void {
    this.myModifier.width(100).height(100).margin(10)
  }
  build() {
    Column() {
      Button($r("app.string.EntryAbility_label"))
        .margin(10)
        .onClick(() => {
          console.log("Modifier","onClick")
          this.index ++;
          if(this.index %2 === 1){
            (this.myModifier as MyModifier).setGroup1()
            console.log("Modifier","setGroup1")
          }else{
            (this.myModifier as MyModifier).setGroup2()
            console.log("Modifier","setGroup2")
          }
        })
      Button($r("app.string.EntryAbility_label"))
        .margin(10)
        .onClick(() => {
          this.myModifier.width(300)
        })
      MyImage1({modifier:this.myModifier})
    }
    .width('100%')
  }
}