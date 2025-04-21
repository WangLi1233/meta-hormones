export class WebScript {
  // 页面开始重绘js脚本
  static readonly domStartScript= ``
  // 页面结束重绘js脚本
  static readonly domEndScript= `console.log('VisitDubai-end js init start=====>');
try {
    function appendStyle(){
        let allStyle = '';
        // 隐藏cookie弹窗
        const hideCookieBox = '.cc-revoke,div[aria-label="cookieconsent"]{display:none!important;}'
        // 隐藏顶部收藏按钮提示框
        const hideTopCollectionTip = '.tp-popup{display:none!important}'
        // 隐藏底部模块
        const hideFooter = '.footer{display:none!important}'
        // 隐藏其他登录方式按钮
        const otherLoginMethod  = 'main .lr>.row:nth-last-child(2),main .lr>.row:nth-last-child(3){display:none!important}'
        // 隐藏页面中的广告
        const hideBanner = '.banner{display:none!important;}'
        // 隐藏navmenu里面的相关网站
        const hideRelatedWeb = '.related-sites{display:none!important;}'
        // 隐藏所有邮箱链接跳转
        const emailAStyle = 'a[href^="mailto:"]{pointer-events: none;text-decoration: none;}'
        // 隐藏分享模块
        const hideShareModule = '.social-sharing{display:none!important;}'
        // 修改个人中心我的账户页面更多按钮文本颜色
        const updateSeeMoreBtnStyle ='.see-more__link-mobile span{color:#ffffff!important;}';
        // 屏蔽应用下载入口
        const hideAppDownloadEntry = '.mobile-bt,.download-section-single, .sticky-banner{display:none!important;}'
        // deals&offers页面的分享入口隐藏
        const hideShareLinkInDeals = '.deal__actions-share-wrapper{display:none!important}'
        //隐藏分享入口
        const shareStyle = 'div[data-cy="social-sharing"]{display:none!important}'
        // 弹窗隐藏
        const dislogStyle = '.grecaptcha-badge{display:none!important}'
        //隐藏对话窗口
        const hiddenChatStyle = 'div[data-cy="happiness-meter"]{display:none!important}'



        allStyle = hideCookieBox + hideTopCollectionTip + hideFooter + otherLoginMethod + hideBanner + hideRelatedWeb + emailAStyle + hideShareModule
                   + updateSeeMoreBtnStyle + hideAppDownloadEntry + hideShareLinkInDeals + shareStyle + dislogStyle + hiddenChatStyle
        const styleId = 'webview-VisitDubai';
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
  function transImg(){

    var originFetch = window.fetch;
    window.fetch = function(...args){
        if(args[0].includes("https://Fid.visitdubai.com/api/account/Register")){
            args[0] = "https://fid.visitdubai.com/api/account/Register"
            let origin_json_data = JSON.parse(args[1].body);
            origin_json_data.ClientId = 'vd_app_3_0';
            args[1].body = JSON.stringify(origin_json_data);
        }
        return originFetch.apply(this, args);
    }


    const imgElement = document.querySelector('img[src="-/media/Common/logos/logo-dubai-grey-75x29.svg?h=29&iar=0&w=75"]');
    const loginImg = document.querySelector('img[src="-/media/Common/icons-and-logos/navbar/login.svg?h=400&iar=0&w=400"]')
    if (imgElement) {
    // 替换src属性为指定的url标签格式
    imgElement.src = 'https://www.visitdubai.com/en/-/media/Common/logos/logo-dubai-grey-75x29.svg?h=29&iar=0&w=75';
        console.log('src已替换为新的url格式');
    } else {
        console.log('未找到匹配的img元素');
    }

    if (loginImg) {
    // 替换src属性为指定的url标签格式
    loginImg.src = 'https://www.visitdubai.com/en/-/media/Common/icons-and-logos/navbar/login.svg?h=400&iar=0&w=400';
        console.log('src已替换为新的url格式');
    } else {
        console.log('未找到匹配的img元素');
    }


    const aElements = document.querySelectorAll('a[href*="/plan-your-trip/dubai-apps"]');
    if (aElements.length > 0) {
      aElements.forEach(aElement => {
        const parentElement = aElement.parentElement;
        parentElement.style.display = 'none';
        console.log('父级元素的display已设置为none');
      });
    } else {
      console.log('未找到匹配的a标签');
    }

    if(location.href.includes("plan-your-trip/practical-information")){
        const bookingObserver = new MutationObserver((mutationsList, observer) => {

            // 选择所有class为cc-summary的元素
            const ccSummaryElements = document.querySelectorAll('.cc-summary');
            if (ccSummaryElements.length > 0) {
                bookingObserver.disconnect(); // 停止监听
                console.log('找到cc-summary元素:');
                // 遍历每个cc-summary元素
                ccSummaryElements.forEach(element => {
                // 检查该元素的子节点中是否存在a标签，且href包含api.whatsapp.com
                const aElement = element.querySelector('a[href*="api.whatsapp.com"]');

                if (aElement) {
                    // 找到包含该a标签的cc-summary元素
                    console.log('找到包含api.whatsapp.com的a标签的cc-summary元素:', element);
                    // 可以在这里对element进行操作，例如隐藏它
                    element.style.display = 'none';
                }
                });
            } else {
                console.log('未找到class为cc-summary的元素');
            }
        })
        // 开始观察
        bookingObserver.observe(document.body, { childList: true, subtree: true });
    }



  }
  transImg()
} catch (error) {
    console.log(error, 'error=====>');
}

console.log('VisitDubai-end js init end=====>');`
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