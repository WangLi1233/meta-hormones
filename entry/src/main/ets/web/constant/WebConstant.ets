
export const networkErrJudge = (errInfo: string) => {
  const errInfoArr: string[] = ['ERR_INTERNET_DISCONNECTED', 'ERR_PROXY_CONNECTION_FAILED']
  return errInfoArr.includes(errInfo)
}