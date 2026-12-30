/// 底座通用错误码, 仅承载跨模块基础错误分类
enum AppErrorCode {
  unknown('UNKNOWN', '发生未知错误, 请稍后重试'),
  invalidCredential('INVALID_CREDENTIAL', '主密码错误或认证失败'),
  vaultLocked('VAULT_LOCKED', '密码库已锁定, 请先解锁'),
  cryptoFailure('CRYPTO_FAILURE', '加解密处理失败'),
  storageFailure('STORAGE_FAILURE', '本地存储读写失败'),
  networkFailure('NETWORK_FAILURE', '网络连接或通信失败'),
  invalidFormat('INVALID_FORMAT', '数据格式无效或已损坏'),
  permissionDenied('PERMISSION_DENIED', '缺少必要的系统权限');

  const AppErrorCode(this.code, this.defaultMessage);

  final String code;
  final String defaultMessage;
}
