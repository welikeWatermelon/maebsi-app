import XCTest

/// 가짜 서버(scripts/fake-server.py)를 켜 두고 앱을 실제로 눌러 본다. 지나가는 화면마다 사진을 남긴다.
@MainActor
final class ScreenTests: XCTestCase {
    /// GitHub의 Mac은 느릴 때가 있어서 넉넉히 기다린다.
    private static let timeout: TimeInterval = 60
    private let app = XCUIApplication()

    override nonisolated func setUp() {
        continueAfterFailure = false
    }

    func test옷을_밀면_전날로_가고_오늘로_누르면_돌아온다() {
        launch()
        waitForPhoto()
        takeScreenshot("main")

        app.swipeRight()
        let goToday = app.buttons["오늘로"]
        XCTAssertTrue(goToday.waitForExistence(timeout: Self.timeout))
        waitForPhoto()
        takeScreenshot("main-yesterday")

        goToday.tap()
        XCTAssertTrue(app.staticTexts["오늘"].waitForExistence(timeout: Self.timeout))
        app.swipeLeft()
        XCTAssertTrue(app.staticTexts["오늘"].exists, "오늘보다 뒤로는 갈 수 없다")
    }

    func test스타일을_바꾸면_옷이_바뀐다() {
        launch()
        tapButton("캐주얼")
        let selectedCasual = app.buttons.matching(NSPredicate(format: "label == '캐주얼' AND selected == true"))
        XCTAssertTrue(selectedCasual.firstMatch.waitForExistence(timeout: Self.timeout))
        waitForPhoto()
        takeScreenshot("main-casual")
    }

    func test캘린더에서_날짜를_누르면_그날_옷을_보여준다() {
        launch()
        tapButton("캘린더 열기")
        XCTAssertTrue(app.staticTexts["그날의 옷"].waitForExistence(timeout: Self.timeout))
        waitForPhoto()
        takeScreenshot("calendar-outfit")
        tapButton("해")
        XCTAssertTrue(app.staticTexts["그날의 해"].waitForExistence(timeout: Self.timeout))
        waitForPhoto()
        takeScreenshot("calendar-sun")
        tapButton("달")
        XCTAssertTrue(app.staticTexts["그날의 달"].waitForExistence(timeout: Self.timeout))
        waitForPhoto()
        takeScreenshot("calendar-moon")

        let recordedDays = app.scrollViews.buttons.matching(NSPredicate(format: "enabled == true"))
        recordedDays.element(boundBy: 0).tap()
        XCTAssertTrue(app.buttons["캘린더 열기"].waitForExistence(timeout: Self.timeout))
    }

    func test알림_창에서_시각을_고른다() {
        launch()
        tapButton("아침 알림 시간")
        XCTAssertTrue(app.staticTexts["알림을 켜면 아침마다 옷차림을 보내드려요"].waitForExistence(timeout: Self.timeout))
        takeScreenshot("alarm-off")

        app.switches["아침 알림"].switches.firstMatch.tap()
        let turnedOnMessage = app.staticTexts["매일 7:00에 미니멀 옷차림을 보내드려요"]
        allowNotifications(until: turnedOnMessage)
        XCTAssertTrue(turnedOnMessage.exists)
        app.otherElements["분"].swipeUp(velocity: .slow)
        waitForPhoto()
        takeScreenshot("alarm-on")
        XCTAssertFalse(turnedOnMessage.exists, "분을 굴리면 시각이 바뀐다")
        tapButton("완료")
        XCTAssertTrue(app.buttons["캘린더 열기"].isHittable)
    }

    func test사진이_없으면_색과_이름으로_보여준다() {
        launch(scenario: "no-photo")
        waitForPhoto()
        takeScreenshot("no-photo")
    }

    func test오늘_추천이_없으면_준비_중이라고_알려준다() {
        launch(scenario: "preparing")
        XCTAssertTrue(app.staticTexts["오늘 옷차림을\n준비하고 있어요"].waitForExistence(timeout: Self.timeout))
        takeScreenshot("preparing")
    }

    func test불러오지_못하면_다시_시도할_수_있다() {
        launch(scenario: "broken")
        XCTAssertTrue(app.buttons["다시 시도"].waitForExistence(timeout: Self.timeout))
        takeScreenshot("failed")
    }

    private func launch(scenario: String = "") {
        app.launchArguments = [
            "-APIBaseURL", "http://localhost:3000/\(scenario)",
            // 앞 테스트가 저장한 설정에 영향을 받지 않게 한다.
            "-category", "MINIMAL",
            "-alarmIsOn", "NO", "-alarmHour", "7", "-alarmMinute", "0",
            "-AppleLanguages", "(ko)",
        ]
        app.launch()
        XCTAssertTrue(app.staticTexts["오늘"].waitForExistence(timeout: Self.timeout))
    }

    private func tapButton(_ name: String) {
        let button = app.buttons[name]
        XCTAssertTrue(button.waitForExistence(timeout: Self.timeout), "\(name) 버튼이 없다")
        button.tap()
    }

    /// 사진이 다 뜨고 움직임이 끝날 때까지
    private func waitForPhoto() {
        Thread.sleep(forTimeInterval: 3)
    }

    /// 허락을 묻는 창은 처음 한 번만, 늦게 뜰 수도 있다.
    private func allowNotifications(until element: XCUIElement) {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allow = springboard.buttons.matching(NSPredicate(format: "label IN {'Allow', '허용'}")).firstMatch
        let deadline = Date.now.addingTimeInterval(Self.timeout)
        while !element.exists, Date.now < deadline {
            if allow.exists {
                allow.tap()
            }
            Thread.sleep(forTimeInterval: 1)
        }
    }

    private func takeScreenshot(_ name: String) {
        let screen = app.windows.firstMatch.frame.height < 700 ? "small" : "regular"
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = "\(screen)-\(name)"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
