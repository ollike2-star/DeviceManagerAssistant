import SwiftUI

/// 设备宕机管理：暂时不开发，保留菜单入口与模块位置，后续在此扩展。
struct DowntimePlaceholderView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "wrench.and.screwdriver")
                .font(.system(size: 56))
                .foregroundStyle(.orange)
            Text("设备宕机管理")
                .font(.title2.bold())
            Text("功能开发中，敬请期待。\n具体功能确定后将在此上线。")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
        }
        .padding(24)
        .navigationTitle("设备宕机管理")
        .navigationBarTitleDisplayMode(.inline)
    }
}
