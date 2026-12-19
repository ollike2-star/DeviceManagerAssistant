import SwiftUI

/// 共缺记录详情：全部字段 + 大图，支持编辑与删除。
struct MaskDefectDetailView: View {
    @EnvironmentObject private var store: RecordStore
    @Environment(\.dismiss) private var dismiss
    let recordID: UUID

    @State private var showingEdit = false
    @State private var showingDeleteConfirm = false
    @State private var showingFullImage = false

    private var record: MaskDefectRecord? {
        store.record(id: recordID)
    }

    var body: some View {
        Group {
            if let record {
                List {
                    if let image = ImageStore.load(fileName: record.imageFileName) {
                        Section("共缺图片") {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .onTapGesture { showingFullImage = true }
                        }
                    }
                    Section("共缺信息") {
                        fieldRow("共缺线别", record.line)
                        fieldRow("制程", record.process)
                        fieldRow("Mask ID", record.maskID)
                        fieldRow("共缺位置", record.position)
                        fieldRow("首枚基板ID", record.firstSubstrateID)
                        fieldRow("GPIS检出信息", record.gpisInfo)
                        if !record.note.isEmpty {
                            fieldRow("备注", record.note)
                        }
                    }
                    Section("记录时间") {
                        fieldRow("创建时间",
                                 record.createdAt.formatted(date: .abbreviated, time: .standard))
                        fieldRow("更新时间",
                                 record.updatedAt.formatted(date: .abbreviated, time: .standard))
                    }
                    Section {
                        Button(role: .destructive) {
                            showingDeleteConfirm = true
                        } label: {
                            Label("删除这条记录", systemImage: "trash")
                        }
                    }
                }
                .navigationTitle("共缺详情")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("编辑") { showingEdit = true }
                    }
                }
                .sheet(isPresented: $showingEdit) {
                    NavigationStack {
                        MaskDefectEditView(record: record)
                    }
                }
                .confirmationDialog("确定删除这条记录？图片也会一并删除。",
                                    isPresented: $showingDeleteConfirm,
                                    titleVisibility: .visible) {
                    Button("删除", role: .destructive) {
                        store.delete(record)
                        dismiss()
                    }
                    Button("取消", role: .cancel) {}
                }
                .fullScreenCover(isPresented: $showingFullImage) {
                    FullImageView(image: ImageStore.load(fileName: record.imageFileName))
                }
            } else {
                Text("记录不存在或已被删除")
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func fieldRow(_ title: String, _ value: String) -> some View {
        HStack(alignment: .top) {
            Text(title)
                .foregroundStyle(.secondary)
                .frame(width: 110, alignment: .leading)
            Text(value.isEmpty ? "—" : value)
                .textSelection(.enabled)
            Spacer()
        }
    }
}

private struct FullImageView: View {
    @Environment(\.dismiss) private var dismiss
    let image: UIImage?

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            }
            VStack {
                HStack {
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 30))
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    .padding()
                }
                Spacer()
            }
        }
        .onTapGesture { dismiss() }
    }
}
