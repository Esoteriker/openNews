# openNews Monorepo

本项目从 0 搭建，目标是本地跑通：
- 抓取 AI 相关新闻（公开 RSS）
- FastAPI 提供“今日列表” API
- SwiftUI App 展示列表/详情并可在应用内打开原文（单 target，支持 iOS/iPadOS + Mac Catalyst）

## 目录结构
```text
openNews/
├─ backend/                 # FastAPI + RSS 抓取服务
├─ app/                     # SwiftUI App (Xcode project)
├─ scripts/dev.sh           # 本地开发一键启动 backend
├─ scripts/check-secrets.sh # 敏感信息扫描
├─ Makefile
└─ README.md
```

## 依赖
- Python 3.11+
- Xcode 26+（含 iOS Simulator）

## 本地开发（10 分钟跑起来）
1. 进入仓库根目录
```bash
cd /Users/xuhaidong/Desktop/project/openNews
```

2. 一键启动 backend（自动检查/创建 venv，缺依赖自动安装）
```bash
make dev
```
你会看到脚本打印：
- `http://127.0.0.1:8000/docs`
- `http://127.0.0.1:8000/feed/today?limit=20`

3. 打开 App
```bash
open app/OpenNewsApp.xcodeproj
```

4. 在 Xcode 运行
- 选择 `OpenNewsApp` scheme
- 选择 iOS Simulator（iPhone 或 iPad）
- 点击 Run
- 或选择 `My Mac (Designed for iPad)` 跑 Mac Catalyst

## backend 单独命令
```bash
make backend-setup
make backend-run
make backend-test
```

## 提交前安全检查（Public 仓库建议）
1. 安装 git hook（只需一次）
```bash
make install-hooks
```
2. 手动跑一次全量扫描（可选但推荐）
```bash
make secrets-check
```

之后每次 `git commit` 会自动运行 staged 文件的敏感信息扫描。

## App baseURL 配置
默认请求后端地址在 [Config.swift](/Users/xuhaidong/Desktop/project/openNews/app/OpenNewsApp/Config.swift)：
```swift
static let baseURL = "http://127.0.0.1:8000"
```
- iOS 模拟器 + 后端同机：保持 `127.0.0.1`
- 真机调试：改成你电脑局域网 IP，例如 `http://192.168.1.23:8000`

## 主要 API
- `GET /health` 健康检查
- `GET /feed/today?limit=10` 今日 AI 新闻列表

## 常见问题

### 1) App 无法加载数据
- 确认 backend 正在运行：`http://127.0.0.1:8000/health`
- 确认 `Config.swift` 中 `baseURL` 指向可访问地址

### 2) `pip install` 失败
- 升级 pip：`python3 -m pip install --upgrade pip`
- 切换网络或镜像后重试

### 3) RSS 返回为空
- 某些 RSS 源会偶发失败，但服务会自动容错（不影响整体）
- 可调整 `backend/app/config.py` 中的 RSS 源列表
