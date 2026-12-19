import SwiftUI

/// Mask 共缺管理：所有共缺信息列表（历史记录），支持搜索、按线别/制程筛选、新增。
struct MaskDefectListView: View {
    @EnvironmentObject private var store: RecordStore
    @State private var searchText = ""
    @State private var lineFilter: String? = nil
    @State private var processFilter: String? = nil
    @State private var showingAdd = false

    private var filtered: [MaskDefectRecord] {
        store.sortedRecords.filter { r in
            r.matches(searchText: searchText)
                && (lineFilter == nil || r.line == lineFilter)
                && (processFilter == nil || r.process == processFilter)
        }
    }

    var body: some View {
        List {
            if filtered.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "tray")
                        .font(.system(size: 44))
                        .foregroundStyle(.secondary)
                    Text(store.records.isEmpty ? "暂无共缺记录\n点右上角 + 新增第一条" : "没有符合条件的记录")
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
                .listRowSeparator(.hidden)
            }

            ForEach(filtered) { record in
                NavigationLink {
                    MaskDefectDetailView(recordID: record.id)
                } label: {
                    RecordRow(record: record)
                }
            }
            .onDelete { offsets in
                for index in offsets {
                    store.delete(filtered[index])
                }
            }
        }
        .navigationTitle("Mask共缺管理")
        .searchable(text: $searchText, prompt: "搜索线别 / 制程 / Mask ID / 基板ID")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Picker("共缺线别", selection: $lineFilter) {
                        Text("全部线别").tag(String?.none)
                        ForEach(store.allLines, id: \.self) { line in
                            Text(line).tag(String?.some(line))
                        }
                    }
                    Picker("制程", selection: $processFilter) {
                        Text("全部制程").tag(String?.none)
                        ForEach(store.allProcesses, id: \.self) { process in
                            Text(process).tag(String?.some(process))
                        }
                    }
                } label: {
                    Image(systemName: (lineFilter == nil && processFilter == nil)
                          ? "line.3.horizontal.decrease.circle"
                          : "line.3.horizontal.decrease.circle.fill")
                }
                .accessibilityLabel("筛选")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingAdd = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("新增记录")
            }
        }
        .sheet(isPresented: $showingAdd) {
            NavigationStack {
                MaskDefectEditView(record: nil)
            }
        }
    }
}

private struct RecordRow: View {
    let record: MaskDefectRecord

    var body: some View {
        HStack(spacing: 12) {
            thumbnail
            VStack(alignment: .leading, spacing: 4) {
                Text("\(record.line) · \(record.process)")
                    .font(.headline)
                Text("Mask ID：\(record.maskID)")
                    .font(.subheadline)
                if !record.position.isEmpty {
                    Text("共缺位置：\(record.position)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Text(record.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var thumbnail: some View {
        if let image = ImageStore.load(fileName: record.imageFileName) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        } else {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(.tertiarySystemFill))
                .frame(width: 56, height: 56)
                .overlay {
                    Image(systemName: "photo")
                        .foregroundStyle(.secondary)
                }
        }
    }
}
