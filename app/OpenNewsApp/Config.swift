import Foundation

enum AppConfig {
    // For iOS Simulator running on the same Mac as backend.
    // If you run on a physical iPhone/iPad, change to your Mac LAN IP,
    // for example: "http://192.168.1.23:8000".
    static let baseURL = "http://127.0.0.1:8000"
    static let todayFeedLimit = 20
}
