import { BaseWebConfig } from './base/BaseWebConfig'
import { webview } from '@kit.ArkWeb'

@ComponentV2
export struct WebComponent {
  @Param config: BaseWebConfig = new BaseWebConfig("", new webview.WebviewController())

  build() {
    Web({ src: this.config.src, controller: this.config.controller })
      .attributeModifier(this.config.getObservedModifier())
      .javaScriptAccess(this.config.javaScriptAccess)
      .onlineImageAccess(this.config.onlineImageAccess)
      .domStorageAccess(this.config.domStorageAccess)
      .databaseAccess(this.config.databaseAccess)
      .javaScriptProxy(this.config.getJavaScriptProxy())
  }
}