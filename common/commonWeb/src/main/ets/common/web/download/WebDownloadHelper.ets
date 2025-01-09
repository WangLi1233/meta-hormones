import { webview } from '@kit.ArkWeb';
import { Context } from '@kit.AbilityKit';

import fs from '@ohos.file.fs';

export class WebDownloadHelper {
  controller: webview.WebviewController
  delegate: webview.WebDownloadDelegate = new webview.WebDownloadDelegate();
  download: webview.WebDownloadItem = new webview.WebDownloadItem();
  failedData: Uint8Array = new Uint8Array();

  constructor(controller: webview.WebviewController) {
    this.controller = controller
  }

  public init(downloadDir: string) {
    // let downloadDir = context.cacheDir + "/web/download"
    if (!fs.accessSync(downloadDir)) {
      fs.mkdirSync(downloadDir)
    }
    try {
      this.delegate.onBeforeDownload((webDownloadItem: webview.WebDownloadItem) => {
        // console.log("will start a download.");
        // 传入一个下载路径，并开始下载。
        webDownloadItem.start(downloadDir + "/" + webDownloadItem.getSuggestedFileName());
      })
      this.delegate.onDownloadUpdated((webDownloadItem: webview.WebDownloadItem) => {
        // console.log("download update percent complete: " + webDownloadItem.getPercentComplete());
        this.download = webDownloadItem;
      })
      this.delegate.onDownloadFailed((webDownloadItem: webview.WebDownloadItem) => {
        // console.log("download failed guid: " + webDownloadItem.getGuid());
        // 序列化失败的下载到一个字节数组。
        this.failedData = webDownloadItem.serialize();
      })
      this.delegate.onDownloadFinish((webDownloadItem: webview.WebDownloadItem) => {
        // console.log("download finish guid: " + webDownloadItem.getGuid());
      })
      this.controller.setDownloadDelegate(this.delegate);
    } catch (error) {
      // console.error(`ErrorCode: ${(error as BusinessError).code},  Message: ${(error as BusinessError).message}`);
    }
  }

  /*使用Web组件的下载能力来下载指定的url, 比如下载网页中指定的图片。*/
  public startDownload(url: string) {
    this.controller.startDownload(url);
  }

  /*恢复一个失败的下载任务。或者恢复被取消的下载任务。*/
  public resumeDownload() {
    try {
      webview.WebDownloadManager.resumeDownload(webview.WebDownloadItem.deserialize(this.failedData));
    } catch (error) {
      // console.error(`ErrorCode: ${(error as BusinessError).code},  Message: ${(error as BusinessError).message}`);
    }
  }

  /*取消一个正在下载的下载任务。*/
  public cancel() {
    try {
      this.download.cancel();
    } catch (error) {
      // console.error(`ErrorCode: ${(error as BusinessError).code},  Message: ${(error as BusinessError).message}`);
    }
  }

  /*暂停一个正在下载的下载任务。*/
  public pause() {
    try {
      this.download.pause();
    } catch (error) {
      // console.error(`ErrorCode: ${(error as BusinessError).code},  Message: ${(error as BusinessError).message}`);
    }
  }

  /*恢复一个暂停的下载任务。*/
  public resume() {
    try {
      this.download.resume();
    } catch (error) {
      // console.error(`ErrorCode: ${(error as BusinessError).code},  Message: ${(error as BusinessError).message}`);
    }
  }
}