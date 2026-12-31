# 核心密码库数据表设计

## app_meta 表

存储本地实例的基础设施级键值元数据（如实例 `device_id` 与后续同步游标）。

**字段**

| 字段名 | 类型 | 约束(PK/FK/UNIQUE/NOT NULL/DEFAULT) | 说明（枚举须写全映射） |
| ------ | ---- | ----------------------------------- | ---------------------- |
| key | TEXT | PK, NOT NULL | 元数据键名 |
| value | TEXT | NOT NULL | 元数据值 |
| updated_at | INTEGER | NOT NULL | 最后更新 UTC 毫秒时间戳 |

**索引**

| 索引名 | 类型 | 字段 | 理由（必须说明具体查询场景） |
| ------ | ---- | ---- | ---------------------------- |
| sqlite_autoindex_app_meta_1 | 主键唯一 | key | 启动时按 `key` 精确读取 `device_id` 等基础配置 |

**关系**

| 关系 | 目标表 | 关联字段 | 说明 |
| ---- | ------ | -------- | ---- |
| 逻辑关联 | vault_items | value (`device_id`) -> updated_by_device_id | 记录条目的最后修改来源实例 |

**建表 SQL**

```sql
CREATE TABLE app_meta (
    key TEXT NOT NULL PRIMARY KEY,
    value TEXT NOT NULL,
    updated_at INTEGER NOT NULL
);
```

## vault_items 表

存储密码条目主体数据、回收站状态与跨端同步所需的版本和墓碑元数据。

**字段**

| 字段名 | 类型 | 约束(PK/FK/UNIQUE/NOT NULL/DEFAULT) | 说明（枚举须写全映射） |
| ------ | ---- | ----------------------------------- | ---------------------- |
| id | TEXT | PK, NOT NULL | 条目 UUID v4 |
| item_type | TEXT | NOT NULL, DEFAULT 'login' | 条目类型标识（预留扩展位） |
| title | TEXT | NOT NULL | 条目标题（彻底删除墓碑为空串） |
| username | TEXT | NOT NULL, DEFAULT '' | 登录账号/邮箱/手机号 |
| password | TEXT | NOT NULL, DEFAULT '' | 密码正文 |
| urls_json | TEXT | NOT NULL, DEFAULT '[]' | 多网址 JSON 字符串数组 |
| notes | TEXT | NOT NULL, DEFAULT '' | 多行备注正文 |
| custom_fields_json | TEXT | NOT NULL, DEFAULT '[]' | 自定义字段 JSON 对象数组 |
| is_favorite | INTEGER | NOT NULL, DEFAULT 0 | 是否收藏（0 = 否, 1 = 是） |
| revision | INTEGER | NOT NULL, DEFAULT 1 | 本地单调递增修改版本号 |
| content_hash | TEXT | NOT NULL | 规范内容的 64 位 BLAKE2b 十六进制摘要 |
| updated_by_device_id | TEXT | NOT NULL | 最后修改此条目的设备标识 |
| created_at | INTEGER | NOT NULL | 创建 UTC 毫秒时间戳 |
| updated_at | INTEGER | NOT NULL | 最后修改 UTC 毫秒时间戳 |
| trashed_at | INTEGER | NULL | 移入回收站 UTC 毫秒时间戳（NULL 表示未进回收站） |
| deleted_at | INTEGER | NULL | 彻底删除墓碑 UTC 毫秒时间戳（非 NULL 时敏感字段已清空） |

**索引**

| 索引名 | 类型 | 字段 | 理由（必须说明具体查询场景） |
| ------ | ---- | ---- | ---------------------------- |
| idx_vault_items_active_updated | 普通复合 | deleted_at, trashed_at, updated_at | 按活跃态或回收站态过滤列表并按更新时间倒序展示 |
| idx_vault_items_favorite | 普通复合 | deleted_at, trashed_at, is_favorite | 收藏分区筛选与列表收藏置顶排序 |
| idx_vault_items_updated_at | 普通 | updated_at | 后续局域网与 `.aster` 增量同步按时间游标扫描变更记录 |

**关系**

| 关系 | 目标表 | 关联字段 | 说明 |
| ---- | ------ | -------- | ---- |
| N:M | tags | vault_item_tags.item_id / tag_id | 一条密码可绑定多个标签 |
| 1:N | vault_password_history | vault_password_history.item_id | 一条密码拥有多条按时间倒序的修改历史 |

**建表 SQL**

```sql
CREATE TABLE vault_items (
    id TEXT NOT NULL PRIMARY KEY,
    item_type TEXT NOT NULL DEFAULT 'login',
    title TEXT NOT NULL,
    username TEXT NOT NULL DEFAULT '',
    password TEXT NOT NULL DEFAULT '',
    urls_json TEXT NOT NULL DEFAULT '[]',
    notes TEXT NOT NULL DEFAULT '',
    custom_fields_json TEXT NOT NULL DEFAULT '[]',
    is_favorite INTEGER NOT NULL DEFAULT 0,
    revision INTEGER NOT NULL DEFAULT 1,
    content_hash TEXT NOT NULL,
    updated_by_device_id TEXT NOT NULL,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,
    trashed_at INTEGER NULL,
    deleted_at INTEGER NULL
);

CREATE INDEX idx_vault_items_active_updated
    ON vault_items (deleted_at, trashed_at, updated_at);
CREATE INDEX idx_vault_items_favorite
    ON vault_items (deleted_at, trashed_at, is_favorite);
CREATE INDEX idx_vault_items_updated_at
    ON vault_items (updated_at);
```

## tags 表

存储纯多标签组织模型下的全部标签及其软删墓碑。

**字段**

| 字段名 | 类型 | 约束(PK/FK/UNIQUE/NOT NULL/DEFAULT) | 说明（枚举须写全映射） |
| ------ | ---- | ----------------------------------- | ---------------------- |
| id | TEXT | PK, NOT NULL | 标签 UUID v4 |
| name | TEXT | NOT NULL | 标签展示名称 |
| normalized_name | TEXT | NOT NULL | 去空白小写的归一化名称（用于大小写不敏感去重） |
| created_at | INTEGER | NOT NULL | 创建 UTC 毫秒时间戳 |
| updated_at | INTEGER | NOT NULL | 最后修改 UTC 毫秒时间戳 |
| deleted_at | INTEGER | NULL | 软删除同步墓碑 UTC 毫秒时间戳 |

**索引**

| 索引名 | 类型 | 字段 | 理由（必须说明具体查询场景） |
| ------ | ---- | ---- | ---------------------------- |
| idx_tags_normalized_name | 普通复合 | deleted_at, normalized_name | 查询全部未删除标签按名称排序，以及创建/重命名时查重 |

**关系**

| 关系 | 目标表 | 关联字段 | 说明 |
| ---- | ------ | -------- | ---- |
| N:M | vault_items | vault_item_tags.tag_id / item_id | 一个标签可关联多条密码 |

**建表 SQL**

```sql
CREATE TABLE tags (
    id TEXT NOT NULL PRIMARY KEY,
    name TEXT NOT NULL,
    normalized_name TEXT NOT NULL,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,
    deleted_at INTEGER NULL
);

CREATE INDEX idx_tags_normalized_name
    ON tags (deleted_at, normalized_name);
```

## vault_item_tags 表

维护密码条目与标签的多对多关联关系。

**字段**

| 字段名 | 类型 | 约束(PK/FK/UNIQUE/NOT NULL/DEFAULT) | 说明（枚举须写全映射） |
| ------ | ---- | ----------------------------------- | ---------------------- |
| item_id | TEXT | PK, FK(vault_items.id), NOT NULL | 密码条目 ID（级联删除） |
| tag_id | TEXT | PK, FK(tags.id), NOT NULL | 标签 ID（级联删除） |
| created_at | INTEGER | NOT NULL | 关联创建 UTC 毫秒时间戳 |

**索引**

| 索引名 | 类型 | 字段 | 理由（必须说明具体查询场景） |
| ------ | ---- | ---- | ---------------------------- |
| sqlite_autoindex_vault_item_tags_1 | 复合主键 | item_id, tag_id | 按条目查询关联标签并防止重复绑定 |
| idx_vault_item_tags_tag_id | 普通 | tag_id | 按标签统计活跃条目数量以及删除标签时清理关联 |

**关系**

| 关系 | 目标表 | 关联字段 | 说明 |
| ---- | ------ | -------- | ---- |
| N:1 | vault_items | item_id -> vault_items.id | 归属的密码条目 |
| N:1 | tags | tag_id -> tags.id | 归属的标签 |

**建表 SQL**

```sql
CREATE TABLE vault_item_tags (
    item_id TEXT NOT NULL REFERENCES vault_items (id) ON DELETE CASCADE,
    tag_id TEXT NOT NULL REFERENCES tags (id) ON DELETE CASCADE,
    created_at INTEGER NOT NULL,
    PRIMARY KEY (item_id, tag_id)
);

CREATE INDEX idx_vault_item_tags_tag_id
    ON vault_item_tags (tag_id);
```

## vault_password_history 表

追加存储单条密码在本地修改、历史恢复或同步更新前被替换的旧密码快照。

**字段**

| 字段名 | 类型 | 约束(PK/FK/UNIQUE/NOT NULL/DEFAULT) | 说明（枚举须写全映射） |
| ------ | ---- | ----------------------------------- | ---------------------- |
| id | TEXT | PK, NOT NULL | 历史记录 UUID v4 |
| item_id | TEXT | FK(vault_items.id), NOT NULL | 所属密码条目 ID（级联删除） |
| password | TEXT | NOT NULL | 被替换归档的历史密码正文 |
| changed_at | INTEGER | NOT NULL | 归档 UTC 毫秒时间戳 |
| source | TEXT | NOT NULL, DEFAULT 'local_edit' | 归档来源标识 |

**索引**

| 索引名 | 类型 | 字段 | 理由（必须说明具体查询场景） |
| ------ | ---- | ---- | ---------------------------- |
| idx_vault_password_history_item_changed | 普通复合 | item_id, changed_at | 详情页按条目加载密码历史并按归档时间倒序展示与超限清理 |

**关系**

| 关系 | 目标表 | 关联字段 | 说明 |
| ---- | ------ | -------- | ---- |
| N:1 | vault_items | item_id -> vault_items.id | 所属密码条目 |

**建表 SQL**

```sql
CREATE TABLE vault_password_history (
    id TEXT NOT NULL PRIMARY KEY,
    item_id TEXT NOT NULL REFERENCES vault_items (id) ON DELETE CASCADE,
    password TEXT NOT NULL,
    changed_at INTEGER NOT NULL,
    source TEXT NOT NULL DEFAULT 'local_edit'
);

CREATE INDEX idx_vault_password_history_item_changed
    ON vault_password_history (item_id, changed_at);
```
