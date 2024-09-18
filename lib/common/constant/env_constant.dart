abstract class EnvConstants {
  static const String dev = 'DEVELOPMENT';
  static const String stage = 'STAGING';
  static const String preProd = 'PRE_PRODUCTION';
  static const String prod = 'PRODUCTION';

  static const String dbName = 'tijoree';
  static const String dbKey = 'tijoree';

  static const String devBaseUrlDev = 'https://apidev.tijoree.money/';
  static const String stageBaseUrlDev = 'https://apistage.tijoree.money/';
  static const String preProdBaseUrlDev = 'https://apipreprod.tijoree.money/';
  static const String prodBaseUrlDev = 'https://api.tijoree.money/';

  // static const String devS3BaseUrl =
  //     'https://tijoree-uat.s3.ap-south-1.amazonaws.com';
  // static const String stageS3BaseUrl =
  //     'https://tijoree-uat.s3.ap-south-1.amazonaws.com';
  // static const String preProdS3BaseUrl =
  //     'https://tijoree-live.s3.ap-south-1.amazonaws.com';
  // static const String prodS3BaseUrl =
  //     'https://tijoree-live.s3.ap-south-1.amazonaws.com';

  static const timeout = Duration(seconds: 30);
}
