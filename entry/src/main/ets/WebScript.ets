export class WebScript {
  // 页面开始加载js脚本
  static readonly pageStartScript= ``
  // 页面加载完成js脚本
  static readonly pageEndScript= `console.log('===================>onPageEnd')
try {
    function bridge() {
        window.jsBridge.jsBridgeMethod({
          "appMethodName": "showNetworkError",
          "bridgeData": {},
          "jsMethodName": "showNetworkErrorCb",
          "bridgeFlagData": {},
          "bridgeFlagData": {},
          "bridgeCode": "",
        })
    }
    setTimeout(() => {
      bridge();
    }, 3000);
} catch (error) {
    console.log(error, 'error=====>');
}
`
  // 页面白屏检测js脚本
  static readonly whiteScreenScript= ``
}