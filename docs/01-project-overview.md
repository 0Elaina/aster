# 项目概览

Aster 是一款本地优先、零云服务、离机端到端加密的跨平台密码管理器（Windows + Android），信任用户本机与操作系统安全边界，打开即直入工作区，将密码学加密聚焦于数据离机后的全部同步与导出通道。

## 技术栈

| 维度 | 选型 | 说明 |
| ---- | ---- | ---- |
| 跨端框架 | Flutter 3.44.x / Dart 3.12.x | 单工程双端构建（Windows + Android） |
| 状态与路由 | `flutter_riverpod`、`go_router` | 响应式流驱动与多分支工作区壳层 |
| 领域建模 | `freezed`、`json_serializable` | 强类型不可变模型与 JSON 序列化 |
| 本地存储 | `drift`、`sqlite3`、`path_provider` | 标准 SQLite + WAL 模式，支持 Windows 绿色目录直接迁移 |
| 离机密码学 | `sodium`（libsodium）、`uuid` | XChaCha20-Poly1305、X25519/Ed25519、BLAKE2b、无偏随机源、Argon2id |
| 同步与导入 | `bonsoir`、`shelf`、`dio`、`qr_flutter`、`mobile_scanner`、`file_picker`、`csv` | 局域网发现/直连、离线二维码、`.aster` 增量包与 CSV/Markdown 导入 |
| 桌面与界面 | `window_manager`、`flex_color_scheme`、`figma_squircle`、`phosphoricons_flutter`、`flutter_animate`、`animations` | 一体化桌面标题栏、Liquid Glass 材质、平滑圆角与响应式壳层 |

## 模块拓扑

```mermaid
flowchart LR
    App["App 入口与路由壳层"] --> Vault["Vault 核心密码库"]
    App --> Sync["Sync 跨端同步"]
    App --> Settings["Settings 偏好设置"]

    Vault --> CoreDb["Core 本地数据库 (Drift/SQLite)"]
    Vault --> CoreCrypto["Core 密码学原语 (libsodium)"]
    Vault --> CoreClip["Core 安全剪贴板"]
    Vault --> CoreUi["Core 主题与公共组件"]

    Sync --> CoreDb
    Sync --> CoreCrypto
    Settings --> CoreStorage["Core 便携存储路径"]
    Settings --> CoreClip
```

## 核心架构约定

- **本地无门禁与离机端到端加密**：不设主密码与应用内锁屏门禁，本地采用标准 SQLite 以便携迁移；任何离机通道（局域网同步、离线二维码、`.aster` 文件）均通过 `libsodium` 端到端加密。
- **Windows 便携优先**：程序目录可写时默认在同级 `data/` 下维护 `vault/`、`logs/`、`config/`，拷至其他设备可直接打开；仅安装于只读目录且未自定义路径时回退系统应用数据目录。
- **同步防覆盖基线**：所有可同步实体使用 UUID 主键，维护递增 `revision`、`content_hash`、`updated_by_device_id` 与同步墓碑 `deleted_at`；为保持 Windows 绿色便携零写入 `AppData`，本地实例标识随库存于 `app_meta`，若同一便携副本被复制到两台并行同步的设备，后续同步配对握手阶段检测到标识冲突时自动为本端重置新标识。未来跨端同步遵循“单方修改快进 + 双端离线并发冲突生成冲突副本 + 密码变更必入历史”。
