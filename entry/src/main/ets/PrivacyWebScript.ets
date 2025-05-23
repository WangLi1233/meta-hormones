export class PrivacyWebScript {
  // 页面开始重绘js脚本
  static readonly domStartScript= `console.log('VisitDubai-end js init end=====>111')try {
    function appendStyle(){
        let allStyle = 'header,footer{display:none!important}';
        const styleId = 'webview-VisitDubai-privacy';
        let styleDom = document.getElementById(styleId);
        if (!styleDom) {
            styleDom = document.createElement('style');
            styleDom.id = styleId;
        }
        styleDom.innerText = allStyle;
        document.head.appendChild(styleDom)
        return true;
    }
    appendStyle()


} catch (error) {
    console.log(error, 'error=====>');
}`
  // 页面结束重绘js脚本
  static readonly domEndScript= `console.log('VisitDubai-end js init start=====>7777');
try {
    function appendStyle(){
        let allStyle = 'header,footer{display:none!important}';
        const styleId = 'webview-VisitDubai-privacy';
        let styleDom = document.getElementById(styleId);
        if (!styleDom) {
            styleDom = document.createElement('style');
            styleDom.id = styleId;
        }
        styleDom.innerText = allStyle;
        document.head.appendChild(styleDom)
        return true;
    }
    appendStyle()


} catch (error) {
    console.log(error, 'error=====>');
}

console.log('VisitDubai-end js init end=====>');`
  // 页面开始加载js脚本
  static readonly pageStartScript= `console.log('VisitDubai-end js init end=====>333')try {
    function appendStyle(){
        let allStyle = 'header,footer{display:none!important}';
        const styleId = 'webview-VisitDubai-privacy';
        let styleDom = document.getElementById(styleId);
        if (!styleDom) {
            styleDom = document.createElement('style');
            styleDom.id = styleId;
        }
        styleDom.innerText = allStyle;
        document.head.appendChild(styleDom)
        return true;
    }
    appendStyle()


} catch (error) {
    console.log(error, 'error=====>');
}`
  // 页面加载完成js脚本
  static readonly pageEndScript= ''
  // 页面白屏检测js脚本
  static readonly whiteScreenScript= ``
}