import Foundation

public enum TextInputError: LocalizedError {
    case notConnected, unsupported, noInputField, empty, tooLong

    public var errorDescription: String? {
        switch self {
        case .notConnected: return "TVとの接続が切れています。再接続してください。"
        case .unsupported: return "このTVは文字入力に対応していません。"
        case .noInputField: return "TVで検索欄を選んでから、もう一度送ってください。"
        case .empty: return "送る文字を入力してください。"
        case .tooLong: return "文字が長すぎます。1,000文字以内を目安に短くしてください。"
        }
    }
}

/// Accessed only on the connection queue. Android editor offsets are UTF-16 units.
struct TextInputState {
    private var imeCounter: Int32?
    private var fieldCounter: Int32?
    private var hasField = false

    mutating func receive(_ message: Remote_RemoteMessage) {
        if message.hasRemoteImeKeyInject {
            let inject = message.remoteImeKeyInject
            // App changes / field closure must not reuse the previous editor's counters.
            self = TextInputState()
            if inject.hasAppInfo { imeCounter = inject.appInfo.counter }
            if inject.hasTextFieldStatus {
                fieldCounter = inject.textFieldStatus.counterField
                hasField = true
            }
        } else if message.hasRemoteImeShowRequest {
            let request = message.remoteImeShowRequest
            if request.hasRemoteTextFieldStatus {
                fieldCounter = request.remoteTextFieldStatus.counterField
                hasField = true
            }
        } else if message.hasRemoteImeBatchEdit {
            let edit = message.remoteImeBatchEdit
            if imeCounter == nil || imeCounter == 0 { imeCounter = edit.imeCounter }
            if fieldCounter == nil || fieldCounter == 0 { fieldCounter = edit.fieldCounter }
        }
    }

    func message(for text: String) throws -> Remote_RemoteMessage {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { throw TextInputError.empty }
        guard text.utf16.count <= 1_000 else { throw TextInputError.tooLong }
        guard hasField, let imeCounter, let fieldCounter else { throw TextInputError.noInputField }
        var message = Remote_RemoteMessage()
        message.remoteImeBatchEdit.imeCounter = imeCounter
        message.remoteImeBatchEdit.fieldCounter = fieldCounter
        var edit = Remote_RemoteEditInfo()
        edit.insert = 1
        edit.textFieldStatus.value = text
        edit.textFieldStatus.start = Int32(text.utf16.count)
        edit.textFieldStatus.end = Int32(text.utf16.count)
        message.remoteImeBatchEdit.editInfo = [edit]
        return message
    }
}
