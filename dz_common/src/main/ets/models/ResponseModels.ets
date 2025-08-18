export interface IBasicResponse {}

export interface IHuaweiTokenResponse extends IBasicResponse {
  scope: string,
  access_token: string,
  refresh_token: string,
  token_type: string,
  expires_in: number,
  id_token: string
}

export interface IHuaweiLoginResponse extends IBasicResponse {
  code: string
  openID?: string,
  unionID?: string,
  mobileNumber?: string,
  purePhoneNumber?: string,
  phoneCountryCode?: string
}