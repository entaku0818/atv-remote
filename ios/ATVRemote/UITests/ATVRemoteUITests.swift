import XCTest

final class ATVRemoteUITests: XCTestCase {
    func testStoreScreenshots() {
        let app = XCUIApplication()
        app.launchArguments += ["--store-screenshots"]
        app.launch()
        XCTAssertTrue(app.buttons["settings"].waitForExistence(timeout: 10))
        let home = XCTAttachment(screenshot: app.screenshot())
        home.name = "01-home"
        home.lifetime = .keepAlways
        add(home)
        app.staticTexts["リビングのTV"].tap()
        XCTAssertTrue(app.buttons["決定"].waitForExistence(timeout: 5))
        let remote = XCTAttachment(screenshot: app.screenshot())
        remote.name = "02-remote"
        remote.lifetime = .keepAlways
        add(remote)
        app.navigationBars.buttons.element(boundBy: 0).tap()
        let help = app.buttons["接続できないとき"]
        if !help.isHittable { app.swipeUp() }
        XCTAssertTrue(help.waitForExistence(timeout: 5))
        help.tap()
        XCTAssertTrue(app.navigationBars["接続ガイド"].waitForExistence(timeout: 5))
        let guide = XCTAttachment(screenshot: app.screenshot())
        guide.name = "03-guide"
        guide.lifetime = .keepAlways
        add(guide)
    }

    func testRemoteControlsStayInPlaceAndURLSheetPreservesInput() {
        let app = XCUIApplication()
        app.launchArguments += ["--store-screenshots"]
        app.launch()
        app.staticTexts["リビングのTV"].tap()
        let center = app.buttons["決定"]
        XCTAssertTrue(center.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["tvPower"].exists)
        XCTAssertFalse(app.textFields["appLinkURL"].exists)
        let initialCenter = center.frame.midY
        attach(app, name: "implementation-remote")
        center.tap()
        XCTAssertTrue(app.staticTexts["remoteResult"].waitForExistence(timeout: 5))
        XCTAssertEqual(center.frame.midY, initialCenter, accuracy: 1)
        attach(app, name: "implementation-feedback")

        app.buttons["openAppLink"].tap()
        let input = app.textFields["appLinkURL"]
        XCTAssertTrue(input.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["TVで開く"].isEnabled)
        input.tap()
        input.typeText("https://example.com/video")
        XCTAssertTrue(app.buttons["TVで開く"].isEnabled)
        attach(app, name: "implementation-url-sheet")
        app.buttons["閉じる"].tap()
        XCTAssertTrue(center.waitForExistence(timeout: 5))
        XCTAssertEqual(center.frame.midY, initialCenter, accuracy: 1)
        app.buttons["openAppLink"].tap()
        XCTAssertEqual(input.value as? String, "https://example.com/video")
    }

    func testTextInputSheetRetainsJapaneseAndRejectsDisconnectedSend() {
        let app = XCUIApplication()
        app.launchArguments += ["--store-screenshots"]
        app.launch()
        app.staticTexts["リビングのTV"].tap()
        let open = app.buttons["openTextInput"]
        XCTAssertTrue(open.waitForExistence(timeout: 5))
        if !open.isHittable { app.swipeUp() }
        open.tap()
        let input = app.textFields["tvSearchText"]
        XCTAssertTrue(input.waitForExistence(timeout: 5))
        let send = app.buttons["テレビへ送る"]
        XCTAssertFalse(send.isEnabled)
        input.tap()
        input.typeText("日本語の番組")
        XCTAssertTrue(send.isEnabled)
        send.tap()
        XCTAssertTrue(app.staticTexts["textInputResult"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["textInputResult"].label.contains("接続が切れています"))
        app.buttons["閉じる"].tap()
        open.tap()
        XCTAssertEqual(input.value as? String, "日本語の番組")
        attach(app, name: "japanese-text-input")
    }

    func testRemoteAtAccessibilityTextSize() {
        let app = XCUIApplication()
        app.launchArguments += [
            "--store-screenshots",
            "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"
        ]
        app.launch()
        let device = app.staticTexts["リビングのTV"]
        for _ in 0..<5 where !device.isHittable { app.swipeUp() }
        XCTAssertTrue(device.waitForExistence(timeout: 5))
        device.tap()
        let center = app.buttons["決定"]
        XCTAssertTrue(center.waitForExistence(timeout: 5))
        let urlButton = app.buttons["openAppLink"]
        for _ in 0..<4 where !urlButton.isHittable { app.swipeUp() }
        XCTAssertTrue(urlButton.isHittable)
        attach(app, name: "implementation-accessibility-text")
        urlButton.tap()
        XCTAssertTrue(app.textFields["appLinkURL"].waitForExistence(timeout: 5))
    }

    private func attach(_ app: XCUIApplication, name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func testSettingsAndPrivacyAreAvailableWithoutATV() {
        let app = XCUIApplication()
        app.launch()
        let settings = app.buttons["settings"]
        XCTAssertTrue(settings.waitForExistence(timeout: 10))
        settings.tap()
        XCTAssertTrue(app.buttons["プライバシーについて"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["購入を復元"].exists)
        XCTAssertFalse(app.buttons["買い切りで全機能を解除"].exists)
        app.buttons["プライバシーについて"].tap()
        XCTAssertTrue(app.staticTexts["収集するデータ"].waitForExistence(timeout: 5))
    }

    func testInvalidManualAddressDoesNotOfferConnection() {
        let app = XCUIApplication()
        app.launch()
        let input = app.textFields["manualIP"]
        XCTAssertTrue(input.waitForExistence(timeout: 10))
        input.tap()
        input.typeText("999.999.999.999")
        XCTAssertFalse(app.buttons["このIPアドレスに接続"].exists)
    }
}
