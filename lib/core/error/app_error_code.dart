/// 底座通用错误码, 仅承载跨模块基础错误分类
enum AppErrorCode {
  unknown('UNKNOWN', '发生未知错误, 请稍后重试'),
  invalidCredential('INVALID_CREDENTIAL', '口令错误或身份认证失败'),
  notFound('NOT_FOUND', '目标记录不存在'),
  validationFailure('VALIDATION_FAILURE', '输入内容不符合要求'),
  cryptoFailure('CRYPTO_FAILURE', '加解密处理失败'),
  storageFailure('STORAGE_FAILURE', '本地存储读写失败'),
  networkFailure('NETWORK_FAILURE', '网络连接或通信失败'),
  invalidFormat('INVALID_FORMAT', '数据格式无效或已损坏'),
  permissionDenied('PERMISSION_DENIED', '缺少必要的系统权限');

  const AppErrorCode(this.code, this.defaultMessage);

  final String code;
  final String defaultMessage;
}
