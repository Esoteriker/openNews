# openNews Monorepo

本项目从 0 搭建，目标是本地跑通：
- 抓取 AI 相关新闻（公开 RSS）
- FastAPI 提供“今日列表 + 详情” API
- SwiftUI App 展示列表/详情（单 target，支持 iOS/iPadOS + Mac Catalyst）

## 目录结构
```text
openNews/
├─ backend/                 # FastAPI + RSS 抓取服务
├─ app/                     # SwiftUI App (Xcode project)
├─ Makefile
└─ README.md
```

## 依赖
- Python 3.10+
- Xcode 26+（含 iOS Simulator）

## 一键启动（后端）
```bash
make backend-setup
make backend-run
```

启动后：
- API: http://127.0.0.1:8000/api/v1/news/today
- Swagger(OpenAPI): http://127.0.0.1:8000/docs
- ReDoc: http://127.0.0.1:8000/redoc

## 后端测试
```bash
make backend-test
```

## 启动 App
```bash
open app/OpenNewsApp.xcodeproj
```
在 Xcode 中：
1. 选择 `OpenNewsApp` scheme
2. 选择 iOS 模拟器运行（支持 iPhone/iPad）
3. 或选择 `My Mac (Designed for iPad)` 走 Mac Catalyst

默认请求后端地址：`http://127.0.0.1:8000`。

## 常见问题

### 1) App 无法加载数据
- 确认后端正在运行：`http://127.0.0.1:8000/health`
- 确认 iOS 模拟器与本机都使用 `127.0.0.1:8000`

### 2) `pip install` 失败
- 升级 pip：`python3 -m pip install --upgrade pip`
- 切换网络或镜像后重试

### 3) RSS 返回为空
- Google News RSS 可能在某些时段无“今日”匹配项，可稍后重试
- 也可调整 `backend/app/services/rss_service.py` 中的 feed 或关键词

## 主要 API
- `GET /health` 健康检查
- `GET /api/v1/news/today?limit=30` 今日 AI 新闻列表
- `GET /api/v1/news/{news_id}` 今日新闻详情
