# App (SwiftUI)

## 运行步骤
1. 先启动后端：`uvicorn app.main:app --reload`（在 `backend/` 目录）
2. 打开工程：`open app/OpenNewsApp.xcodeproj`
3. Xcode 选择 `OpenNewsApp` scheme
4. 选择 iOS Simulator（或 `My Mac (Designed for iPad)`）
5. 点击 Run

## 配置后端地址（本地开发）
编辑 [Config.swift](/Users/xuhaidong/Desktop/project/openNews/app/OpenNewsApp/Config.swift)：

```swift
static let baseURL = "http://127.0.0.1:8000"
```

- 模拟器 + 后端同机：使用 `127.0.0.1`
- 真机调试：改为电脑局域网 IP，例如 `http://192.168.1.23:8000`

App 默认请求：`GET /feed/today?limit=20`
