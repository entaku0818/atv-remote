import XCTest
@testable import ATVRemoteKit

final class TextInputTests: XCTestCase {
    func testJapaneseAndEmojiRoundTripUsesUTF16Cursor() throws {
        var state = focusedState(ime: 7, field: 12)
        let text = "日本語 番組📺か\u{3099}"
        let message = try state.message(for: text)
        let decoded = try Remote_RemoteMessage(serializedBytes: message.serializedData())
        let batch = decoded.remoteImeBatchEdit
        XCTAssertEqual(batch.imeCounter, 7)
        XCTAssertEqual(batch.fieldCounter, 12)
        XCTAssertEqual(batch.editInfo.count, 1)
        XCTAssertEqual(batch.editInfo[0].insert, 1)
        XCTAssertEqual(batch.editInfo[0].textFieldStatus.value, text)
        XCTAssertEqual(batch.editInfo[0].textFieldStatus.start, Int32(text.utf16.count))
        XCTAssertEqual(batch.editInfo[0].textFieldStatus.end, Int32(text.utf16.count))
        var changed = Remote_RemoteMessage()
        changed.remoteImeKeyInject.appInfo.counter = 8
        changed.remoteImeKeyInject.textFieldStatus.counterField = 13
        state.receive(changed)
        XCTAssertEqual(try state.message(for: "次の番組").remoteImeBatchEdit.fieldCounter, 13)
    }

    func testMissingFieldAndAppChangeRejectStaleEditor() throws {
        var state = TextInputState()
        XCTAssertThrowsError(try state.message(for: "検索"))
        state = focusedState(ime: 1, field: 2)
        var changed = Remote_RemoteMessage()
        changed.remoteImeKeyInject.appInfo.appPackage = "other.app"
        state.receive(changed)
        XCTAssertThrowsError(try state.message(for: "検索"))
        var batch = Remote_RemoteMessage()
        batch.remoteImeBatchEdit.imeCounter = 3
        batch.remoteImeBatchEdit.fieldCounter = 4
        state.receive(batch)
        XCTAssertThrowsError(try state.message(for: "検索"))
    }

    func testShowRequestAndBatchFallbackIncludingZeroCounters() throws {
        var state = TextInputState()
        var batch = Remote_RemoteMessage()
        batch.remoteImeBatchEdit.imeCounter = 0
        batch.remoteImeBatchEdit.fieldCounter = 0
        state.receive(batch)
        var show = Remote_RemoteMessage()
        show.remoteImeShowRequest.remoteTextFieldStatus.counterField = 0
        state.receive(show)
        XCTAssertEqual(try state.message(for: "番組").remoteImeBatchEdit.imeCounter, 0)
        show.remoteImeShowRequest.remoteTextFieldStatus.counterField = 9
        state.receive(show)
        XCTAssertEqual(try state.message(for: "番組").remoteImeBatchEdit.fieldCounter, 9)
    }

    func testEmptyOversizeAndResetAreRejectedWithoutChangingText() throws {
        var state = focusedState(ime: 1, field: 2)
        XCTAssertThrowsError(try state.message(for: " \n"))
        XCTAssertThrowsError(try state.message(for: String(repeating: "📺", count: 501)))
        XCTAssertNoThrow(try state.message(for: String(repeating: "あ", count: 1_000)))
        let padded = try state.message(for: " 前後の空白 ")
        XCTAssertEqual(padded.remoteImeBatchEdit.editInfo[0].textFieldStatus.value, " 前後の空白 ")
        state = TextInputState()
        XCTAssertThrowsError(try state.message(for: "再接続"))
    }

    private func focusedState(ime: Int32, field: Int32) -> TextInputState {
        var state = TextInputState()
        var message = Remote_RemoteMessage()
        message.remoteImeKeyInject.appInfo.counter = ime
        message.remoteImeKeyInject.textFieldStatus.counterField = field
        state.receive(message)
        return state
    }
}
