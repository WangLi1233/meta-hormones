
export const networkErrJudge = (errInfo: string) => {
  const errInfoArr: string[] = ['ERR_INTERNET_DISCONNECTED', 'ERR_PROXY_CONNECTION_FAILED', 'ERR_CACHE_LOCK_TIMEOUT']
  return errInfoArr.includes(errInfo)
}