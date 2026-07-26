import XCTest

/// 最小冒烟用例：只验证 App 能启动、进入前台、首屏有内容，并产出截图。
/// 不依赖具体业务文案，保证 CI 里 `-only-testing LiquorPOSUITests/SmokeTest` 一定能跑通。
///
/// 同时承担 P2 #12「结构断言」基线：对未登录态登录页的关键可达性元素做存在性断言，
/// 防止布局 / 可达性静默回退。这些断言**无需后端**，公开 CI（无后端）可稳定验证。
final class SmokeTest: BaseUITestCase {

    func test_app_launches_and_shows_first_screen() throws {
        // 1) App 已进入前台运行。
        XCTAssertEqual(app.state, .runningForeground, "App 启动后应处于前台运行状态")

        // 2) 首屏至少存在一个可见窗口（视图必然存在）。
        let anyWindow = app.windows.firstMatch
        XCTAssertTrue(anyWindow.exists, "启动后应当存在至少一个窗口")

        // 3) 页面级断言：未登录时首屏应为登录页。
        let loginButton = app.buttons["loginButton"]
        XCTAssertTrue(loginButton.waitForExistence(timeout: 15),
                      "首屏应展示登录按钮（未登录态默认进入登录页）")

        // —— #12 结构断言（登录页，无后端依赖）——
        // 品牌标识必须存在。
        XCTAssertTrue(app.staticTexts["LiquorPOS"].waitForExistence(timeout: 5),
                      "登录页应展示品牌名 LiquorPOS")

        // 「获取验证码」按钮（按 title 定位，静置态为「获取验证码」）。
        XCTAssertTrue(app.buttons["获取验证码"].waitForExistence(timeout: 5),
                      "登录页应存在「获取验证码」按钮")

        // 登录表单应具备其输入域（手机号 / 短信验证码 / 服务地址，至少 3 个文本输入框）。
        XCTAssertGreaterThanOrEqual(app.textFields.count, 3,
                                    "登录表单应至少包含 3 个文本输入框（手机号 / 验证码 / 服务地址）")

        // 4) 记录首屏截图（用于后续视觉回归基线 / Gold Image 比对）。
        attachScreenshot(named: "smoke_first_screen")
    }
}
