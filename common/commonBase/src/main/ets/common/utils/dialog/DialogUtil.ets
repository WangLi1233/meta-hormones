// PromptActionClass.ets
import { BusinessError } from '@kit.BasicServicesKit';
import { ComponentContent, promptAction } from '@kit.ArkUI';
import { UIContext } from '@ohos.arkui.UIContext';
import { Logger } from '../Logger';

export class PromptActionClass {
  static ctx: UIContext;
  static options: promptAction.BaseDialogOptions;
  static contentNode: ComponentContent<Object>
  static setContext(context: UIContext) {
    PromptActionClass.ctx = context;
  }

  static setOptions(options: promptAction.BaseDialogOptions) {
    PromptActionClass.options = options;
  }

  static openDialog(node: ComponentContent<Object>) {
    if (node !== null) {
      PromptActionClass.contentNode = node;
      PromptActionClass.ctx.getPromptAction()
        .openCustomDialog(node, PromptActionClass.options)
        .then(() => {
          Logger.debug('OpenCustomDialog complete.')
        })
        .catch((error: BusinessError) => {
          let message = (error as BusinessError).message;
          let code = (error as BusinessError).code;
          Logger.error(`OpenCustomDialog args error code is ${code}, message is ${message}`);
        })
    }
  }

  static closeDialog() {
    if (PromptActionClass.contentNode !== null) {
      PromptActionClass.ctx.getPromptAction()
        .closeCustomDialog(PromptActionClass.contentNode)
        .then(() => {
          Logger.info('CloseCustomDialog complete.')
        })
        .catch((error: BusinessError) => {
          let message = (error as BusinessError).message;
          let code = (error as BusinessError).code;
          Logger.error(`CloseCustomDialog args error code is ${code}, message is ${message}`);
        })
    }
  }
}