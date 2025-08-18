import { IAtomicHwAuthorization } from '../event/IAtomicHwAuthorization';
import { AtomicHwAuthorizationImpl } from '../event/impl/AtomicHwAuthorizationImpl';
import { BaseHelper } from '../base/helper/BaseHelper';

export class AtomicLoginHelper extends BaseHelper {
  /*
   * @description 华为一键授权
   * @author
   * @date 2025/3/14
   * */
  eventHwAuthorization?: IAtomicHwAuthorization = new AtomicHwAuthorizationImpl();

  getEventHwAuthorization(): IAtomicHwAuthorization | undefined {
    return this.eventHwAuthorization;
  }

  setEventHwAuthorization(Impl?: IAtomicHwAuthorization) {
    this.eventHwAuthorization = Impl;
    return this
  }
}