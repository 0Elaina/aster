/// 密码库条目类型常量(V1 仅暴露登录条目, 预留后续扩展)
abstract final class VaultItemTypes {
  static const String login = 'login';
}

/// 密码历史记录来源常量
abstract final class PasswordHistorySources {
  static const String localEdit = 'local_edit';
  static const String syncArchive = 'sync_archive';
  static const String restore = 'restore';
}

/// 密码库系统保留标签与业务约束常量
abstract final class VaultConstants {
  static const String conflictTagName = '冲突';
  static const int maxTitleLength = 120;
  static const int maxTagNameLength = 32;
  static const int maxCustomFieldLabelLength = 64;
  static const int maxPasswordHistoryPerItem = 50;
}
