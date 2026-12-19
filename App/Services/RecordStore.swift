import Foundation

/// Mask 共缺记录的本地持久化。
/// 数据文件：沙盒 Documents/records.json（带 schema 版本号）。
/// 覆盖安装更新 app 时沙盒保留，历史记录不丢失。
@MainActor
final class RecordStore: ObservableObject {
    @Published private(set) var records: [MaskDefectRecord] = []

    private var fileURL: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("records.json")
    }

    init() {
        load()
    }

    // MARK: - 查询

    /// 按创建时间倒序（最新在前）。
    var sortedRecords: [MaskDefectRecord] {
        records.sorted { $0.createdAt > $1.createdAt }
    }

    var allLines: [String] {
        Array(Set(records.map(\.line).filter { !$0.isEmpty })).sorted()
    }

    var allProcesses: [String] {
        Array(Set(records.map(\.process).filter { !$0.isEmpty })).sorted()
    }

    func record(id: UUID) -> MaskDefectRecord? {
        records.first { $0.id == id }
    }

    // MARK: - 增删改

    func add(_ record: MaskDefectRecord) {
        var r = record
        r.createdAt = Date()
        r.updatedAt = Date()
        records.append(r)
        save()
    }

    func update(_ record: MaskDefectRecord) {
        guard let idx = records.firstIndex(where: { $0.id == record.id }) else { return }
        var r = record
        r.createdAt = records[idx].createdAt
        r.updatedAt = Date()
        // 图片被替换/删除时清理旧图文件
        if records[idx].imageFileName != r.imageFileName {
            ImageStore.delete(fileName: records[idx].imageFileName)
        }
        records[idx] = r
        save()
    }

    func delete(_ record: MaskDefectRecord) {
        ImageStore.delete(fileName: record.imageFileName)
        records.removeAll { $0.id == record.id }
        save()
    }

    // MARK: - 持久化

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else {
            records = []
            return
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let file = try? decoder.decode(RecordStoreFile.self, from: data) {
            // 将来 schema 升级时在此按 file.schemaVersion 做迁移
            records = file.records
        } else if let legacy = try? decoder.decode([MaskDefectRecord].self, from: data) {
            // 兼容无版本号的早期格式
            records = legacy
        } else {
            records = []
        }
    }

    private func save() {
        let file = RecordStoreFile(schemaVersion: RecordStoreFile.currentSchemaVersion,
                                   records: records)
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(file) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
