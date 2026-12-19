import Foundation

/// 远程 version.json 的格式（示例见工程根目录 version.json）：
/// {
///   "latestVersion": "1.1.0",
///   "releaseNotes": "更新说明…",
///   "downloadURL": "https://…/DeviceManagerAssistant.ipa"
/// }
struct RemoteVersionInfo: Codable {
    var latestVersion: String
    var releaseNotes: String?
    var downloadURL: String
}

/// 软件更新检查。
/// 侧载 / LiveContainer 场景：发现新版后跳转下载新 IPA，覆盖安装即可，
/// 沙盒数据（历史记录与图片）会保留。
enum UpdateChecker {
    /// 默认检查地址。发新版前把 version.json 放到一个可公开访问的地址，
    /// 并把这里改成那个地址；也可以在 app「设置」页里直接修改，无需重新打包。
    static let defaultVersionJSONURL = "https://raw.githubusercontent.com/ollike2-star/DeviceManagerAssistant/main/version.json"

    private static let urlDefaultsKey = "updateCheckURL"

    static var versionJSONURLString: String {
        get {
            let saved = UserDefaults.standard.string(forKey: urlDefaultsKey) ?? ""
            return saved.isEmpty ? defaultVersionJSONURL : saved
        }
        set {
            UserDefaults.standard.set(newValue, forKey: urlDefaultsKey)
        }
    }

    /// 当前 app 版本号（MARKETING_VERSION）。
    static var currentVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }

    static var currentBuild: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }

    enum CheckResult {
        case upToDate(current: String)
        case updateAvailable(info: RemoteVersionInfo, current: String)
        case failed(message: String)
    }

    static func check() async -> CheckResult {
        guard let url = URL(string: versionJSONURLString) else {
            return .failed(message: "更新检查地址无效，请在设置中检查。")
        }
        do {
            var request = URLRequest(url: url)
            request.cachePolicy = .reloadIgnoringLocalCacheData
            request.timeoutInterval = 15
            let (data, response) = try await URLSession.shared.data(for: request)
            if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                return .failed(message: "服务器返回 \(http.statusCode)，暂时无法检查更新。")
            }
            let info = try JSONDecoder().decode(RemoteVersionInfo.self, from: data)
            if isVersion(info.latestVersion, newerThan: currentVersion) {
                return .updateAvailable(info: info, current: currentVersion)
            }
            return .upToDate(current: currentVersion)
        } catch {
            return .failed(message: "检查更新失败：\(error.localizedDescription)")
        }
    }

    /// 语义化版本比较，如 "1.10.0" > "1.9.0"。
    static func isVersion(_ candidate: String, newerThan current: String) -> Bool {
        let a = candidate.split(separator: ".").map { Int($0) ?? 0 }
        let b = current.split(separator: ".").map { Int($0) ?? 0 }
        let count = max(a.count, b.count)
        for i in 0..<count {
            let av = i < a.count ? a[i] : 0
            let bv = i < b.count ? b[i] : 0
            if av != bv { return av > bv }
        }
        return false
    }
}
