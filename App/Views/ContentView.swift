import SwiftUI

/// 主菜单：Mask共缺管理 / 设备宕机管理，右上角进入设置（检查更新等）。
struct ContentView: View {
    @State private var updateInfo: RemoteVersionInfo? = nil
    @State private var showUpdateAlert = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                NavigationLink {
                    MaskDefectListView()
                } label: {
                    MenuCard(title: "Mask共缺管理",
                             subtitle: "共缺记录查看、新增与历史查询",
                             systemImage: "square.grid.3x3.fill",
                             color: .blue)
                }

                NavigationLink {
                    DowntimePlaceholderView()
                } label: {
                    MenuCard(title: "设备宕机管理",
                             subtitle: "功能开发中",
                             systemImage: "wrench.and.screwdriver.fill",
                             color: .orange)
                }

                Spacer()

                Text("版本 \(UpdateChecker.currentVersion) (\(UpdateChecker.currentBuild))")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(20)
            .navigationTitle("设备管理助手")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        SettingsView()
                    } label: {
                        Image(systemName: "gearshape.fill")
                    }
                    .accessibilityLabel("设置")
                }
            }
            .task {
                // 启动时静默检查更新；失败不打扰用户，手动检查在设置页。
                if case .updateAvailable(let info, _) = await UpdateChecker.check() {
                    updateInfo = info
                    showUpdateAlert = true
                }
            }
            .alert("发现新版本", isPresented: $showUpdateAlert, presenting: updateInfo) { info in
                Button("稍后再说", role: .cancel) {}
                Button("下载更新") {
                    if let url = URL(string: info.downloadURL) {
                        UIApplication.shared.open(url)
                    }
                }
            } message: { info in
                Text("最新版本 \(info.latestVersion)，当前版本 \(UpdateChecker.currentVersion)。\n\(info.releaseNotes ?? "")\n下载新版 IPA 覆盖安装即可，历史记录不会丢失。")
            }
        }
    }
}

private struct MenuCard: View {
    let title: String
    let subtitle: String
    let systemImage: String
    let color: Color

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: systemImage)
                .font(.system(size: 34))
                .foregroundStyle(.white)
                .frame(width: 64, height: 64)
                .background(color, in: RoundedRectangle(cornerRadius: 14))
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.title2.bold())
                    .foregroundStyle(.primary)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundStyle(.secondary)
        }
        .padding(18)
        .background(Color(.secondarySystemBackground),
                    in: RoundedRectangle(cornerRadius: 16))
    }
}
