import XCTest

/// 最小冒烟用例：只验证 App 能启动、进入前台、首屏有内容，并产出一张截图。
/// 不依赖具体业务文案，保证 CI 里 `-only-testing LiquorPOSUITests` 一定能跑通。
final class SmokeTest: BaseUITestCase {

    func test_app_launches_and_shows_first_screen() throws {
        // 1) App 已进入前台运行。
        XCTAssertEqual(app.state, .runningForeground, "App 启动后应处于前台运行状态")

        // 2) 首屏至少存在一个可见窗口（视图必然存在）。
        let anyWindow = app.windows.firstMatch
        XCTAssertTrue(anyWindow.exists, "启动后应当存在至少一个窗口")

        // 3) 页面级断言：未登录时首屏应为登录页，登录按钮可见。
        //    （accessibilityIdentifier 已在 LoginView 的登录按钮上标注，见 P3 #18。）
        let loginButton = app.buttons["loginButton"]
        XCTAssertTrue(loginButton.waitForExistence(timeout: 15),
                      "首屏应展示登录按钮（未登录态默认进入登录页）")

        // 4) 记录首屏截图（用于后续视觉回归基线）。
        attachScreenshot(named: "smoke_first_screen")
    }
}
