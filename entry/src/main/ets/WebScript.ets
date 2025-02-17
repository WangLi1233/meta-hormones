export class WebScript {
  // 页面开始加载js脚本
  static readonly pageStartScript= ``
  // 页面加载完成js脚本
  static readonly pageEndScript= `console.log('===================>onPageEnd')
try {
    (function () {
        const pushState = history.pushState
        const replaceState = history.replaceState
        history.pushState = function (...args) {
          pushState.apply(this, args)
          window.dispatchEvent(new Event('pushstate'))
          window.dispatchEvent(new Event('locationchange'))
        }
        history.replaceState = function (...args) {
          replaceState.apply(this, args)
          window.dispatchEvent(new Event('replacestate'))
          window.dispatchEvent(new Event('locationchange'))
        }
        window.addEventListener('popstate', () => {
          window.dispatchEvent(new Event('locationchange'))
        })
      })()
      function getAllA() {
        const allA = document.querySelectorAll('a')
        allA.forEach(item => {
          if(item.href.includes('mailto:')) {
            item.addEventListener('click', function(event) {
              window.jsBridge.jsBridgeMethod({
                "appMethodName": "jsBridgeEmail",
                "bridgeData": {
                  url: item.href
                 },
                "jsMethodName": "",
                "bridgeFlagData": {},
                "bridgeFlagData": {},
                "bridgeCode": "",
              });
              event.preventDefault()
            })
          }
          if(item.href.includes('tel:')) {
            item.addEventListener('click', function(event) {
              window.jsBridge.jsBridgeMethod({
                "appMethodName": "jsBridgeCallMake",
                "bridgeData": {
                  url: item.href
                 },
                "jsMethodName": "",
                "bridgeFlagData": {},
                "bridgeFlagData": {},
                "bridgeCode": "",
              });
              event.preventDefault()
            })
            event.preventDefault()
          }
        })
      }


      const observer = new MutationObserver(() => {
        getAllA()
        const homeDialog = document.querySelector('.mobilefullscreenappbanner .mobilefullscreenappbanner-close-button')
        if(homeDialog) {
          homeDialog.click()
        }
      });
      // 开始观察整个文档
      observer.observe(document, { childList: true, subtree: true });

      if(window.location.href.indexOf('https://www.zenhotels.com/accounts/login/social/redirect/ok/') > -1) {
        window.location.href = 'https://www.zenhotels.com/?sid=4bb7a1a4-e4bd-4bf4-a329-d07d05b8a85f'
      }

     function appendStyle() {
        let allStyle = "";

        // 隐藏cookie弹窗
        const cookieDialogStyle = '.Card-module__card--2M8K0.Card-module__card_rounded_m--1umzu.BottomPopup-module__popup--3nxym, .Card_card__JdqEy.Card_card_rounded_m___lSgW.BottomPopup_popup__VK1mg { display: none }'
        // 隐藏顶部下载
        const topDownStyle = '.layout-mobile > div:has(.mobileappbanner.external), .MobileAppSmartBanner_wrapper__5DXU9 { display: none !important }'
        // 隐藏首页弹出下载应用
        const homeDowmStyle = '.mobilefullscreenappbanner, .homepage-mobile-wrapper, .MobileAppWidget-module__button-wrapper--1PyBh { display: none }'
        // 隐藏首页底部
        const homeFooterStyle = '.zen-footer { display: none } .layout::after, .body-serp .layout::after { height: 35px }'
        // 隐藏酒店详情底部
        const hotelDetailStyle = '.Footer_footer__vKcok, .PolicyBlock_wrapper__iMRXI:has(.MobileBadge_link__PpZDT), .PolicyBlock__wrapper--1Lk17:has(.MobileBadge__link--33TRb.MobileBadge__link_store_appStore--qYNpZ) { display: none }'
        // 隐藏客户询问
        const hideCustomerAsk = '.SupportWidget-module__messengers--3GrfT { display: none !important }'
        // 隐藏关于我们界面下载
        const hideAboutStyle = '.zenorders-mobile, .zenabout-features-item-content-app, .zenabout-features-item-content-google { display: none }'
        // 隐藏关于 广告商
        const hideAdvertiser = '.zennavigation-item.zennavigation-item-advertisers { display: none }'
        // 隐藏google快速登录
        const hideGoogleLoginStyle = '#credential_picker_container { display: none }'
        // 隐藏facebook登录
        const hideFacebookLoginStyle = '.Socials-module__social--q3Nwd:has(path[d="M23.974 40V24.498h4.438L29 19.156h-5.026l.008-2.674c0-1.393.137-2.14 2.212-2.14h2.775V9H24.53c-5.33 0-7.207 2.591-7.207 6.95v3.207H14v5.342h3.323V40h6.651Z"]) { display: none }'
        // 隐藏paypal支付
        const hidePaypalStyle = '.paymenttypes-fields .paymentypes-field-label:has(.paymenttypes-field-image.paymenttypes-field-image-paypal) { display: none }'
        // 隐藏返回按钮 和 转发按钮
        const hideForwardStyle = '.hotels-pagination .zenpagination { display: none }'
        // 隐藏酒店详情 广告
        const hideHotelDetailsAdvertisement = '.zen-roomspage-footer-ads { display: none }'
        allStyle = cookieDialogStyle + topDownStyle + homeDowmStyle + homeFooterStyle + hotelDetailStyle + hideCustomerAsk + hideAboutStyle + hideAdvertiser + hideGoogleLoginStyle
        + hideFacebookLoginStyle + hidePaypalStyle + hideForwardStyle + hideHotelDetailsAdvertisement;

        if(window.location.href.includes('https://www.zenhotels.com/legal/site/privacy-policy-advertisement/')){
          // 隐私协议页面超出页面部分换行
          const privacyPolicyStyle = 'a { display: inline-block }'
          allStyle += privacyPolicyStyle
        }

        const styleId = 'webview-zenHotel';
        let styleDom = document.getElementById(styleId);
        if (!styleDom) {
            styleDom = document.createElement('style');
            styleDom.id = styleId;
        }
        styleDom.innerText = allStyle;
        if (!document.head) return false;
        document.head.appendChild(styleDom)
        return true;
    }
    appendStyle();
function pollFunction(func, times = 2, interval = 200) {
  let count = 0
  // 设置轮询定时器
  const timerId = setInterval(() => {
    // 如果执行次数达到上限，停止轮询并清除定时器
    if (count >= times) {
      clearInterval(timerId)
      console.log('Reached maximum execution count, stopping polling.')
      return
    }
    // 执行传入的函数，并接收其返回值
    const result = func()
    // 如果返回值满足条件，则停止轮询并清除定时器
    if (result === true) {
      clearInterval(timerId)
      console.log('Condition met, stopping polling.')
      return
    }
    // 增加计数器
    count++
  }, interval)
}
} catch (error) {
    console.log(error, 'error=====>');
}
`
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