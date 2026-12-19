import SwiftUI

/// 新增 / 编辑共缺记录。大按钮、必填校验，适合现场快速录入。
/// record 为 nil 表示新增。
struct MaskDefectEditView: View {
    @EnvironmentObject private var store: RecordStore
    @Environment(\.dismiss) private var dismiss

    let record: MaskDefectRecord?

    @State private var line = ""
    @State private var process = ""
    @State private var maskID = ""
    @State private var position = ""
    @State private var firstSubstrateID = ""
    @State private var gpisInfo = ""
    @State private var note = ""

    /// 当前图片：新选的图片优先，其次是原记录图片。
    @State private var pickedImage: UIImage? = nil
    @State private var imageRemoved = false
    @State private var didLoad = false
    @State private var showingImageSource = false
    @State private var pickerSource: ImagePicker.Source? = nil

    private var isNew: Bool { record == nil }

    private var canSave: Bool {
        !line.trimmingCharacters(in: .whitespaces).isEmpty
            && !process.trimmingCharacters(in: .whitespaces).isEmpty
            && !maskID.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private var displayedImage: UIImage? {
        if let pickedImage { return pickedImage }
        if imageRemoved { return nil }
        return ImageStore.load(fileName: record?.imageFileName)
    }

    var body: some View {
        Form {
            Section("共缺信息（* 为必填）") {
                field("共缺线别 *", text: $line, placeholder: "如：CF1")
                field("制程 *", text: $process, placeholder: "如：曝光")
                field("Mask ID *", text: $maskID, placeholder: "输入 Mask ID")
                field("共缺位置", text: $position, placeholder: "如：左上 / 坐标")
                field("首枚基板ID", text: $firstSubstrateID, placeholder: "首枚检出基板 ID")
            }
            Section("GPIS检出信息") {
                TextEditor(text: $gpisInfo)
                    .frame(minHeight: 80)
            }
            Section("共缺图片") {
                if let image = displayedImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    Button(role: .destructive) {
                        pickedImage = nil
                        imageRemoved = true
                    } label: {
                        Label("删除图片", systemImage: "trash")
                    }
                }
                Button {
                    showingImageSource = true
                } label: {
                    Label(displayedImage == nil ? "添加共缺图片" : "更换图片",
                          systemImage: "camera.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
            }
            Section("备注") {
                TextEditor(text: $note)
                    .frame(minHeight: 60)
            }
        }
        .navigationTitle(isNew ? "新增共缺记录" : "编辑共缺记录")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("取消") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("保存") { save() }
                    .disabled(!canSave)
                    .font(.headline)
            }
        }
        .confirmationDialog("添加共缺图片", isPresented: $showingImageSource,
                            titleVisibility: .visible) {
            if UIImagePickerController.isSourceTypeAvailable(.camera) {
                Button("拍照") { pickerSource = .camera }
            }
            Button("从相册选取") { pickerSource = .photoLibrary }
            Button("取消", role: .cancel) {}
        }
        .sheet(item: $pickerSource) { source in
            ImagePicker(source: source) { image in
                pickedImage = image
                imageRemoved = false
            }
            .ignoresSafeArea()
        }
        .onAppear {
            guard !didLoad else { return }
            didLoad = true
            guard let record else { return }
            line = record.line
            process = record.process
            maskID = record.maskID
            position = record.position
            firstSubstrateID = record.firstSubstrateID
            gpisInfo = record.gpisInfo
            note = record.note
        }
    }

    private func field(_ title: String, text: Binding<String>, placeholder: String) -> some View {
        HStack {
            Text(title)
                .frame(width: 110, alignment: .leading)
            TextField(placeholder, text: text)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
        }
    }

    private func save() {
        var r = record ?? MaskDefectRecord()
        r.line = line.trimmingCharacters(in: .whitespaces)
        r.process = process.trimmingCharacters(in: .whitespaces)
        r.maskID = maskID.trimmingCharacters(in: .whitespaces)
        r.position = position.trimmingCharacters(in: .whitespaces)
        r.firstSubstrateID = firstSubstrateID.trimmingCharacters(in: .whitespaces)
        r.gpisInfo = gpisInfo.trimmingCharacters(in: .whitespacesAndNewlines)
        r.note = note.trimmingCharacters(in: .whitespacesAndNewlines)

        if let pickedImage {
            r.imageFileName = ImageStore.save(pickedImage)
        } else if imageRemoved {
            r.imageFileName = nil
        }

        if isNew {
            store.add(r)
        } else {
            store.update(r)
        }
        dismiss()
    }
}

extension ImagePicker.Source: Identifiable {
    var id: String {
        switch self {
        case .camera: return "camera"
        case .photoLibrary: return "photoLibrary"
        }
    }
}
