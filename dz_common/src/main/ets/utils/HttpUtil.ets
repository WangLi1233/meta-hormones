import { http } from '@kit.NetworkKit';
import { promptAction } from '@kit.ArkUI';
import { BusinessError } from '@ohos.base';

const TAG = "HttpUtil"

export interface HdRequestOptions {
  baseURL?: string
}

export class AtomicLoginHttpUtil {
  baseURL: string = ""

  constructor(options: HdRequestOptions) {
    this.baseURL = options.baseURL || ''
  }

  //
  // get<T>(url: string, data?: Object | Record<string, string>): Promise<BaseResponse<T>> {
  //   console.log('pay_log get', JSON.stringify(data))
  //   return this.request<T>(url, http.RequestMethod.GET, data)
  // }
  //
  // post<T>(url: string, data?: Object | Record<string, string | Record<string, string>>): Promise<BaseResponse<T>> {
  //   return this.request<T>(url, http.RequestMethod.POST, data)
  // }
  //
  // put<T>(url: string, data?: Object | Record<string, string>): Promise<BaseResponse<T>> {
  //   return this.request<T>(url, http.RequestMethod.PUT, data)
  // }
  //
  // delete<T>(url: string, data?: Object | Record<string, string>): Promise<BaseResponse<T>> {
  //   return this.request<T>(url, http.RequestMethod.DELETE, data)
  // }

  request(url: string, method: http.RequestMethod = http.RequestMethod.GET, options?: http.HttpRequestOptions) {
    const httpInstance = http.createHttp()
    if (!options) {
      options = {
        header: {
          'Content-Type': 'application/json'
        },
        method,
        expectDataType: http.HttpDataType.OBJECT
      }
    }

    return httpInstance.request(this.baseURL + url, options).then((res) => {
      return Promise.resolve(res)
    }).catch((err: BusinessError) => {
      promptAction.showToast({ message: '网络错误' })
      return Promise.reject(err)
    }).finally(() => {
      httpInstance.destroy()
    })
  }
}
