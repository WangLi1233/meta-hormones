import BuildProfile from "BuildProfile";

export class AppConfig {
  static readonly BUNDLE_NAME = BuildProfile.BUNDLE_NAME;
  static readonly BUNDLE_TYPE = BuildProfile.BUNDLE_TYPE;
  static readonly VERSION_CODE = BuildProfile.VERSION_CODE;
  static readonly VERSION_NAME = BuildProfile.VERSION_NAME;
  static readonly TARGET_NAME = BuildProfile.TARGET_NAME;
  static readonly PRODUCT_NAME = BuildProfile.PRODUCT_NAME;
  static readonly BUILD_MODE_NAME = BuildProfile.BUILD_MODE_NAME;
  static readonly DEBUG = BuildProfile.DEBUG;
  static readonly isRunTest = BuildProfile.isRunTest;
  // static readonly buildTime = BuildProfile.buildTime;
  // static readonly isTest = BuildProfile.isTest;
  // static readonly isHDC = BuildProfile.isHDC;
  // static readonly isAGC = BuildProfile.isAGC;
  // static readonly isPrint = BuildProfile.isLog;
  static readonly icpNumber = "";
  /************************************url配置****************************************/

  static readonly webUrl="https://fooddelivery.mykeeta.com/mpweb"
}