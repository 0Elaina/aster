# Aster

本地优先、零云服务、离机端到端加密的跨平台密码管理器（Windows + Android），打开直入工作区零心智负担，以局域网直连同步实现零服务器成本与开箱即用体验，并预留可选 WebDAV/网盘密文同步扩展。

## 技术栈

- **框架与语言**：Flutter 3.44.x / Dart 3.12.x（纯 Dart 单工程，仓库根目录即 Flutter 工程；应用标识 `io.github.elaina.aster`；仓库 `https://github.com/0Elaina/aster`）
- **状态管理与路由**：`flutter_riverpod`（配合 `riverpod_annotation` / `riverpod_generator`）、`go_router`
- **强类型模型**：`freezed` + `json_serializable`（通过 `build_runner` 生成）
- **本地数据库**：`drift` + `sqlite3`（本地标准 SQLite，支持 Windows 绿色目录直接迁移）、`path_provider`、`path`
- **离机密码学与标识**：`sodium`（libsodium 原生绑定：XChaCha20-Poly1305 认证加密、X25519/Ed25519 设备配对双向认证、BLAKE2b 内容摘要、无偏密码学安全随机源、Argon2id 离机备份口令派生、`SecureKey` 内存擦除）、`uuid`
- **局域网发现与同步**：`bonsoir`（mDNS 自动发现）、`shelf` + `shelf_router`（嵌入式轻量本地 HTTP 服务）、`dio`（对端同步请求及未来 WebDAV 复用）、`qr_flutter`、`mobile_scanner`
- **导入导出与桌面适配**：`file_picker`、`csv`、`window_manager`、`logger`
- **UI 与视觉体系**：Material 3 + `flex_color_scheme` 深度明暗主题、`figma_squircle` 连续平滑圆角、`phosphoricons_flutter`（支持 Duotone 双色图标）、`flutter_animate` + 官方 `animations` 动效；原生 `BackdropFilter` 液态玻璃浮层（克制用于悬浮导航与关键浮层），响应式跨端布局（Android 底部悬浮导航胶囊 / Windows 左侧悬浮窄轨 + `Ctrl+K` 快捷检索）；界面文案保持简明直白（`密码`、`同步`、`设置`）

## 长期架构与安全约定

- **安全边界与零心智负担**：信任用户本机与操作系统安全边界（防同机偷看交由系统锁屏/系统应用锁），不设反直觉的主密码与强制应用锁门禁，打开即直进工作区；`libsodium` 端到端加密专注保护数据离机后的所有通道（局域网直连、离线二维码、`.aster` 导出/增量包），确保密码绝不依赖云服务且绝不在网络与第三方渠道裸奔。
- **同步与防覆盖基线**：针对“手机常用流量、电脑连 Wi-Fi”的真实场景，V1 无服务器跨端同步采用 3 种互补通道——① 离线加密二维码单条直传（零网络依赖，手机开流量直接扫电脑屏幕秒拿密码）；② 加密增量包 `.aster` 文件跨网分享与自动合并（XChaCha20 密文，可安全经微信传输助手/蓝牙传输）；③ 局域网直连自动全量/增量同步（同 Wi-Fi 或手机热点时自动完成）。同步模型采用“单方修改无冲突快进 + 双端离线并发修改自动生成冲突副本 + 密码变更必入历史”，彻底避免静默覆盖丢数据；同步层保持独立抽象接口，预留未来接入 WebDAV/网盘密文同步扩展。
- **Windows 便携存储优先**：程序目录可写时，数据与日志默认写入同级 `data/` 目录（同时允许用户自定义目录），避免随意写入 C 盘 `AppData`；本地使用标准 SQLite，便携 `data/` 拷至新设备可直接打开。仅当安装于只读系统目录且未自定义时回退系统应用数据目录。兼容标准 Setup 安装包与绿色解压分发。
- **V1 业务范围**：
  1. 核心密码库与极速检索（1 账号 = 1 条目，支持账号/密码/多网址/备注/文本与隐藏自定义字段 + 纯多标签/收藏/回收站 + 本地秒搜与 `Ctrl+K` 浮层，数据模型预留条目类型位与同步元数据）
  2. 批量导入（结构化 Markdown 表格/键值对导入含预览校对、Chrome/Edge/Bitwarden CSV）与单文件加密备份/增量包合并恢复
  3. 自定义密码生成器（基于可见 ASCII 字符，默认强随机预设 + 长度 4~64、字符集与自定义英文符号集自由配置，不处理非 ASCII/Unicode 字符）+ 密码修改历史（查看/复制/一键恢复）
  4. 安全剪贴板（Windows/Android 原生防入剪贴板历史 + 防误清定时清空，支持关闭）+ 3 通道跨端同步（离线加密二维码单条直传 / `.aster` 加密包合并 / 局域网直连同步）
  - V1 明确不包含主密码与内置应用锁、内置 TOTP 2FA（遵守双因素隔离）、Android 系统级 Autofill（V2）、银行卡/SSH 专属表单 UI（V2）。
- **源码组织规则**：按模块/feature 组织——`lib/app/`（应用入口、主题与路由）、`lib/core/`（离机加密、数据库底座、便携路径、日志、安全剪贴板等公共基础设施）、`lib/features/<feature>/`（按业务域内聚组织，不混杂按层平铺）。

## Git 协作规则

- **分支模型**：精简 GitHub Flow。唯一长期分支为 `main`（始终保持可编译可运行）；所有改动在短生命周期分支完成（`feat/<name>`、`fix/<name>`、`refactor/<name>`、`chore/<name>`、`docs/<name>`），验收后由仓库所有者合并回 `main` 并清理旧分支。
- **提交规范**：Conventional Commits 中文摘要 `type(scope): 简短摘要`，`type` 限 `feat|fix|refactor|docs|test|chore|perf|build|style`；单次提交聚焦单个内聚单元（常规 50-200 行净变更）。
- **发版标签**：在 `main` 上打语义化版本标签（`v0.1.0`、`v0.2.0` 等）。
- **协作文件**：`AGENTS.md` 入 `.gitignore` 不提交；`CONTEXT.md` 纳入版本控制并仅在长期事实变化时更新。

## 文档索引

正式文档按模块落地进度维护在 `docs/` 下：
- `docs/01-project-overview.md`（项目概览与模块拓扑）
- `docs/02-feature-requirements.md`（已落地功能边界与规则，分支收口前增量回填）
- `docs/03-database-design/`（数据库规范与表结构，随迁移落地回填）
- `docs/05-engineering-guide.md`（本地构建、Windows/Android 环境与发版说明，待补齐）
