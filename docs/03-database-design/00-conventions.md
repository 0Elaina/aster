# 数据库设计规范

## 引擎与运行模式

- **数据库方言**：SQLite 3（通过 Drift 维护模式与迁移，默认开启 `PRAGMA foreign_keys = ON` 与 `PRAGMA journal_mode = WAL`）。
- **存储位置**：Windows 便携模式下位于 `data/vault/aster.sqlite`，非便携或 Android 位于应用支持目录 `vault/aster.sqlite`。

## 命名与字段约定

- **表名与列名**：统一使用小写下划线（`snake_case`），业务实体表使用复数形式（如 `vault_items`、`tags`）。
- **主键**：所有可同步业务表统一采用客户端生成的 UUID v4 字符串（`TEXT PRIMARY KEY`），不使用自增整型主键，避免跨端合并主键冲突。
- **时间字段**：统一使用 UTC 毫秒级 Unix 时间戳（`INTEGER`），命名以 `_at` 结尾（如 `created_at`、`updated_at`、`trashed_at`、`deleted_at`）。
- **布尔字段**：使用 SQLite 整型映射（`INTEGER NOT NULL DEFAULT 0`，`0 = false`，`1 = true`）。
- **枚举字段**：不在数据库层写死 `CHECK` 约束；类型与来源使用简明字符串常量标识，保持未来扩展兼容。
- **结构化扩展字段**：仅随主条目原子同步的轻量列表（多网址、自定义字段）以规范 JSON 文本存储于主表列，避免跨端合并产生孤立子记录。

## 同步与软删除约定

- **版本与内容指纹**：可同步条目表保存单调递增的 `revision`、64 位十六进制 BLAKE2b 内容摘要 `content_hash` 与最后修改设备标识 `updated_by_device_id`。
- **回收站与墓碑分离**：`trashed_at` 表示用户可见的回收站暂存态；`deleted_at` 表示已彻底清除敏感明文的同步墓碑，用于向其他设备传播删除操作。
