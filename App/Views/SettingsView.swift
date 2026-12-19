import SwiftUI

/// 设置 / 关于：版本信息、手动检查更新、更新检查地址配置。
struct SettingsView: View {
    @EnvironmentObject private var store: RecordStore
    @State private var updateURL = UpdateChecker.versionJSONURLString
    @State private var checking = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var showAlert = false
    @State private var pendingDownloadURL: String? = nil

    var body: some View {
        Form {
            Section("关于") {
                LabeledContent("软件名称", value: "设备管理助手")
                LabeledContent("当前版本",
                               value: "\(UpdateChecker.currentVersion) (\(UpdateChecker.currentBuild))")
                LabeledContent("共缺记录", value: "\(store.records.count) 条")
            }

            Section("软件更新") {
                Button {
                    Task { await checkUpdate() }
                } label: {
                    HStack {
                        Label("检查更新", systemImage: "arrow.down.circle.fill")
                            .font(.headline)
                        Spacer()
                        if checking {
                            ProgressView()
                        }
                    }
                    .frame(minHeight: 44)
                }
                .disabled(checking)

                VStack(alignment: .leading, spacing: 6) {
                    Text("更新检查地址（version.json）")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    TextField("https://…/version.json", text: $updateURL)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                        .font(.footnote)
                    Button("保存地址") {
                        UpdateChecker.versionJSONURLString =
                            updateURL.trimmingCharacters(in: .whitespaces)
                        alertTitle = "已保存"
                        alertMessage = "更新检查地址已保存。"
                        pendingDownloadURL = nil
                        showAlert = true
                    }
                }
                Text("发现新版后下载新 IPA 覆盖安装即可，历史记录和图片保留在手机上，不会丢失。")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("设置")
        .navigationBarTitleDisplayMode(.inline)
        .alert(alertTitle, isPresented: $showAlert) {
            if let pendingDownloadURL {
                Button("稍后再说", role: .cancel) {}
                Button("下载更新") {
                    if let url = URL(string: pendingDownloadURL) {
                        UIApplication.shared.open(url)
                    }
                }
            } else {
                Button("好", role: .cancel) {}
            }
        } message: {
            Text(alertMessage)
        }
    }

    private func checkUpdate() async {
        checking = true
        defer { checking = false }
        // 先保存当前输入框里的地址，再检查
        UpdateChecker.versionJSONURLString = updateURL.trimmingCharacters(in: .whitespaces)
        switch await UpdateChecker.check() {
        case .upToDate(let current):
            alertTitle = "已是最新版本"
            alertMessage = "当前版本 \(current)，没有可用的更新。"
            pendingDownloadURL = nil
        case .updateAvailable(let info, let current):
            alertTitle = "发现新版本 \(info.latestVersion)"
            alertMessage = "当前版本 \(current)。\n\(info.releaseNotes ?? "")"
            pendingDownloadURL = info.downloadURL
        case .failed(let message):
            alertTitle = "检查更新失败"
            alertMessage = message
            pendingDownloadURL = nil
        }
        showAlert = true
    }
}
