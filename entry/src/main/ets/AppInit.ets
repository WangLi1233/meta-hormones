import { SPUtils } from "commonbase";
import { Constant } from "./constant/Constant";

export class AppInit {
  static init(context: Context) {
    SPUtils.setContext(context)
    SPUtils.setPreferencesName(Constant.spName)
  }
}