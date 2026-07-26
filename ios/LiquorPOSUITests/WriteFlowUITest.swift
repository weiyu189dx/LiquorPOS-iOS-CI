import XCTest

/// P2 #17：真实后端写流程级 UI 测试（登录 → 采购创建 → 返回列表）。
///
/// 该用例仅在 CI 后端就绪时运行：`CI_BACKEND_ENABLED=true` 且后端已执行
/// `python3 manage.py seed_ci_data`（仓库 `ios-ci.yml` 的 `ui-tests` 阶段负责启动
/// Django 并 seed）。后端未就绪时整套用例自动跳过，保证分支/本地默认只跑“启动冒烟”。
///
/// 后端 seed 要求（由本仓库 `config/management/commands/seed_ci_data.py` 保证）：
///   - 一个已激活的超级管理员手机号（默认 13800000000），其存在令 `bootstrap_required=False`，
///     且可直接作为登录账号。
///   - dev 模式短信验证码固定为 123456（`LIQUORPOS_SMS_DEV_MODE=1`），由
///     `UI_TEST_PHONE` / `UI_TEST_CODE` 环境变量覆盖；登录前必须先点「获取验证码」种码。
///   - 至少一条供应商、一条商品，供“新建采购单”的 Picker 选择。
final class WriteFlowUITest: BaseUITestCase {

    override func setUpWithError() throws {
        // UI 测试失败立即停止，避免级联刷屏。
        continueAfterFailure = false
        // 真实后端地址已由 BaseUITestCase 通过 UI_API_BASE_URL 注入 -apiBaseURL:。
        try super.setUpWithError()
    }

    func test_purchase_create_and_intake_flow() throws {
        // 后端未启用则跳过（分支/本地默认 CI_BACKEND_ENABLED=false）。
        let backendEnabled = ProcessInfo.processInfo.environment["CI_BACKEND_ENABLED"] == "true"
        try XCTSkipIf(!backendEnabled, "CI_BACKEND_ENABLED 未开启，跳过真实后端写流程测试")

        let phone = ProcessInfo.processInfo.environment["UI_TEST_PHONE"] ?? "13800000000"
        let code = ProcessInfo.processInfo.environment["UI_TEST_CODE"] ?? "123456"

        // 1) 登录
        let phoneField = app.textFields["手机号码"]
        XCTAssertTrue(phoneField.waitForExistence(timeout: 15), "应出现手机号输入框")
        phoneField.tap()
        phoneField.typeText(phone)

        // 先点「获取验证码」把 dev 码（123456）种入后端缓存，否则登录会因查不到码而 401。
        let sendButton = app.buttons["获取验证码"]
        if sendButton.waitForExistence(timeout: 5) {
            sendButton.tap()
        }

        let codeField = app.textFields["短信验证码"]
        XCTAssertTrue(codeField.waitForExistence(timeout: 5), "应出现验证码输入框")
        codeField.tap()
        codeField.typeText(code)

        let loginButton = app.buttons["loginButton"]
        XCTAssertTrue(loginButton.waitForExistence(timeout: 5), "应出现登录按钮")
        loginButton.tap()

        // 2) 进入采购 Tab（登录成功后底部 Tab 栏出现）
        let purchaseTab = app.tabBars.buttons["采购"]
        XCTAssertTrue(purchaseTab.waitForExistence(timeout: 20), "登录后应出现采购 Tab")
        purchaseTab.tap()

        // 3) 新建采购单
        let newButton = app.buttons["新建采购单"]
        XCTAssertTrue(newButton.waitForExistence(timeout: 10), "采购列表应出现新建采购单按钮")
        newButton.tap()

        // 4) 选择供应商/商品并提交（选项文案由 seed 数据决定，这里校验可达性与提交动作）
        let supplierPicker = app.buttons["供应商"]
        if supplierPicker.waitForExistence(timeout: 5) {
            supplierPicker.tap()
            // 选择第一个可选项
            app.pickerWheels.firstMatch.adjust(toPickerWheelValue: "请选择")
        }
        let submitButton = app.buttons["创建采购单"]
        XCTAssertTrue(submitButton.waitForExistence(timeout: 10), "新建表单应出现创建采购单按钮")
        submitButton.tap()

        // 5) 提交成功后应返回采购列表（创建成功会 dismiss 当前表单）
        XCTAssertTrue(app.buttons["新建采购单"].waitForExistence(timeout: 20),
                      "创建采购单后应返回采购列表")

        attachScreenshot(named: "purchase_write_flow")
    }
}
