# Aster

本地优先、零知识端到端加密的跨平台密码管理器（Windows + Android），以局域网直连同步实现零服务器成本与开箱即用体验，并预留可选云端/WebDAV 密文同步扩展。

## 技术栈

- **框架与语言**：Flutter 3.44.x / Dart 3.12.x（纯 Dart 单工程，仓库根目录即 Flutter 工程；应用标识 `io.github.elaina.aster`；仓库 `https://github.com/0Elaina/aster`）
- **状态管理与路由**：`flutter_riverpod`（配合 `riverpod_annotation` / `riverpod_generator`）、`go_router`
- **强类型模型**：`freezed` + `json_serializable`（通过 `build_runner` 生成）
- **本地加密数据库**：`drift` + `sqlite3`（启用原生构建钩子 `sqlite3mc` 实现整库加密）、`path_provider`、`path`
- **密码学与标识**：`sodium`（libsodium 原生绑定：Argon2id 密钥派生、XChaCha20-Poly1305 加密、X25519/Ed25519 设备配对双向认证、`SecureKey` 内存擦除）、`uuid`
- **生物识别与凭据安全**：`local_auth`（Android 指纹/面容、Windows Hello）、`flutter_secure_storage`
- **局域网发现与同步**：`bonsoir`（mDNS 自动发现）、`shelf` + `shelf_router`（嵌入式轻量本地 HTTP 服务）、`dio`（对端同步请求及未来 WebDAV 复用）、`qr_flutter`、`mobile_scanner`
- **导入导出与桌面适配**：`file_picker`、`csv`、`window_manager`、`logger`
- **UI 与视觉体系**：Material 3 + `flex_color_scheme` 深度明暗主题、`figma_squircle` 连续平滑圆角、`phosphoricons_flutter`（支持 Duotone 双色图标）、`flutter_animate` + 官方 `animations` 动效；原生 `BackdropFilter` 液态玻璃浮层（克制用于悬浮导航与关键浮层），响应式跨端布局（Android 底部悬浮导航胶囊 / Windows 左侧悬浮窄轨 + `Ctrl+K` 快捷钩子）；界面文案保持简明直白（`密码`、`同步`、`设置`）

## 长期架构与安全约定

- **零知识端到端加密**：主密码永不离开设备；本地 SQLite 使用 `sqlite3mc` 全盘加密，局域网同步与单文件导出均通过 libsodium 端到端加密。
- **同步扩展边界**：针对“手机常用流量、电脑连 Wi-Fi”的真实场景，V1 无服务器跨端同步采用 3 种互补通道——① 离线加密二维码单条直传（零网络依赖，手机开流量直接扫电脑屏幕秒拿密码）；② 加密增量包 `.aster` 文件跨网分享与自动合并（XChaCha20 密文，可安全经微信传输助手/蓝牙传输）；③ 局域网直连自动全量/增量同步（同 Wi-Fi 或手机热点时自动完成）。同步层保持独立抽象接口，预留未来接入 WebDAV/网盘密文同步扩展。
- **Windows 便携存储优先**：程序目录可写时，数据与日志默认写入同级 `data/` 目录（同时允许用户自定义目录），避免随意写入 C 盘 `AppData`；仅当安装于只读系统目录且未自定义时回退系统应用数据目录。兼容标准 Setup 安装包与绿色解压分发。
- **V1 业务范围**：
  1. 核心密码库与极速检索（账号/密码/网址/备注/自定义字段 + 分类/标签/收藏 + 本地秒搜，数据模型预留条目类型位）
  2. 批量导入（结构化 Markdown 表格/键值对导入含预览校对、Chrome/Edge/Bitwarden CSV）与单文件加密备份/增量包合并恢复
  3. 生物识别解锁 + 克制型后台超时自动锁（支持切为仅手动锁定）
  4. 强密码生成器（强随机默认预设 + 自定义规则）+ 密码修改历史
  5. 安全剪贴板（防误清定时清空，支持关闭）+ 3 通道跨端同步（离线加密二维码单条直传 / `.aster` 加密包合并 / 局域网直连同步）
  - V1 明确不包含内置 TOTP 2FA（遵守双因素隔离）、Android 系统级 Autofill（V2）、银行卡/SSH 专属表单 UI（V2）。
- **源码组织规则**：按模块/feature 组织——`lib/app/`（应用入口、主题与路由）、`lib/core/`（加密、数据库底座、便携路径、日志、安全剪贴板等公共基础设施）、`lib/features/<feature>/`（按业务域内聚组织，不混杂按层平铺）。

## Git 协作规则

- **分支模型**：精简 GitHub Flow。唯一长期分支为 `main`（始终保持可编译可运行）；所有改动在短生命周期分支完成（`feat/<name>`、`fix/<name>`、`refactor/<name>`、`chore/<name>`、`docs/<name>`），验收后由仓库所有者合并回 `main` 并清理旧分支。
- **提交规范**：Conventional Commits 中文摘要 `type(scope): 简短摘要`，`type` 限 `feat|fix|refactor|docs|test|chore|perf|build|style`；单次提交聚焦单个内聚单元（常规 50-200 行净变更）。
- **发版标签**：在 `main` 上打语义化版本标签（`v0.1.0`、`v0.2.0` 等）。
- **协作文件**：`AGENTS.md` 入 `.gitignore` 不提交；`CONTEXT.md` 纳入版本控制并仅在长期事实变化时更新。

## 文档索引

正式文档按模块落地进度维护在 `docs/` 下：
- `docs/01-project-overview.md`（项目概览与模块拓扑，待首轮架构细化后建档）
- `docs/02-feature-requirements.md`（已落地功能边界与规则，分支收口前增量回填）
- `docs/03-database-design/`（数据库规范与表结构，随迁移落地回填）
- `docs/05-engineering-guide.md`（本地构建、Windows/Android 环境与发版说明，待补齐）
