import Foundation

/// 一条 Mask 共缺记录。
struct MaskDefectRecord: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var updatedAt: Date = Date()

    /// 共缺线别（必填）
    var line: String = ""
    /// 制程（必填）
    var process: String = ""
    /// Mask ID（必填）
    var maskID: String = ""
    /// 共缺位置
    var position: String = ""
    /// 首枚基板 ID
    var firstSubstrateID: String = ""
    /// GPIS 检出信息
    var gpisInfo: String = ""
    /// 共缺图片文件名（存放在沙盒 Documents/Images 下），无图为 nil
    var imageFileName: String? = nil
    /// 备注
    var note: String = ""

    var isValid: Bool {
        !line.trimmingCharacters(in: .whitespaces).isEmpty
            && !process.trimmingCharacters(in: .whitespaces).isEmpty
            && !maskID.trimmingCharacters(in: .whitespaces).isEmpty
    }

    func matches(searchText: String) -> Bool {
        let q = searchText.trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { return true }
        let fields = [line, process, maskID, position, firstSubstrateID, gpisInfo, note]
        return fields.contains { $0.localizedCaseInsensitiveContains(q) }
    }
}

/// 本地存储文件结构。带 schema 版本号，app 更新后可按版本迁移，旧数据不丢失。
struct RecordStoreFile: Codable {
    var schemaVersion: Int
    var records: [MaskDefectRecord]

    static let currentSchemaVersion = 1
}
