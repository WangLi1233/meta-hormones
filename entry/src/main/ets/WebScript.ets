export class WebScript {
  // 页面开始加载js脚本
  static readonly pageStartScript= ``
  // 页面加载完成js脚本
  static readonly pageEndScript= ``

  // 页面白屏检测js脚本
  static readonly whiteScreenScript= `console.log('webview白屏检测 =========')
// 添加白屏计数器
let whiteScreenCount = 0;
const MAX_WHITE_SCREEN_COUNT = 1;

function handleWhiteScreen() {
   window.jsBridge.jsBridgeMethod(
     "appMethodName": "showNetworkError",
     "bridgeData": {},
     "jsMethodName": "",
     "bridgeFlagData": {},
     "bridgeFlagData": {},
     "bridgeCode": "",
   })
  // alert('当前由于未知错误出现白屏，请上报问题进行反馈，我们会尽快处理；您可以通过返回或右上角的返回首页离开当前页')
}
function getFileExtension(url) {
const match = url.match(/\.([a-zA-Z0-9]+)(\?|#|$)/);
return match ? match[1] : null;
}

function checkWhiteScreen() {
// 获取页面关键元素
const elements = document.getElementsByTagName('*');
const elementCount = elements.length;
console.log("开始检测白屏，页面内元素：",elementCount);

// 如果是特殊页面 如PDF等等, 页面元素只会有一个
const special = ['pdf']
const filehref = getFileExtension(window.location.href)
if(filehref && special.includes(filehref) ) {
  console.log('检测到特殊url')
  return;
}

// 如果页面元素太少，可能是白屏
if (elementCount < 10) {
  console.log("elementCount < 10");
  handleWhiteScreen();
  return;
}

// 检查页面内容区域
const contentElements = document.querySelectorAll('div, p, img, table, section, main,iframe,link,input,textarea,button,select,option,form');
console.log("页面内元素：",contentElements);


if (contentElements.length <= 0) {
  console.log("没有内容");
  handleWhiteScreen();
}

whiteScreenCount++;
// 达到最大检测次数后停止检测
if (whiteScreenCount >= MAX_WHITE_SCREEN_COUNT) {
  console.log('已达到最大白屏检测次数，停止检测');
  return;
}

// 继续下一次检测
setTimeout(checkWhiteScreen, 1000);
}

setTimeout(checkWhiteScreen, 5000);`
}