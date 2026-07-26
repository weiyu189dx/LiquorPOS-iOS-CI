import XCTest

/// UI 测试基类：负责启动 App、可选业务场景/扫码/后端地址注入、截图归档。
/// 所有页面级 UI 测试都应继承此类，保证启动与截图行为一致。
class BaseUITestCase: XCTestCase {

    /// 测试用的 App 实例，子类在测试中直接使用 `app`。
    let app = XCUIApplication()

    override func setUpWithError() throws {
        // UI 测试失败后立即停止，避免级联失败把日志刷屏。
        continueAfterFailure = false

        // 构造启动参数（仅在有对应环境变量时注入，避免影响正常启动）：
        //   -uiScenario <name>      → App 切到对应 Mock 状态（normal / empty / error ...）
        //   -uiBarcodeFixture:<code>→ 注入固定扫码结果，验证扫码后业务状态机（见 BarcodeScanning.swift）
        //   -apiBaseURL:<url>       → 指向 CI 后端（见 LiquorPOSApp 启动覆盖，默认 127.0.0.1:8000）
        // 仅用于 Preview 与自动化测试，生产环境不得依赖这些参数。
        var launchArguments: [String] = []
        if let scenario = ProcessInfo.processInfo.environment["UI_SCENARIO"] {
            launchArguments += ["-uiScenario", scenario]
        }
        if let barcode = ProcessInfo.processInfo.environment["UI_BARCODE_FIXTURE"] {
            launchArguments.append("-uiBarcodeFixture:" + barcode)
        }
        if let apiBaseURL = ProcessInfo.processInfo.environment["UI_API_BASE_URL"],
           !apiBaseURL.isEmpty {
            launchArguments.append("-apiBaseURL:" + apiBaseURL)
        }
        if !launchArguments.isEmpty {
            app.launchArguments = launchArguments
        }

        app.launch()
    }

    override func tearDownWithError() throws {
        // 每个用例结束都存一张当前界面截图，便于 GitHub Artifact 下载做视觉回归基线。
        attachScreenshot(named: String(describing: type(of: self)))
    }

    /// 把当前界面截图作为 XCTAttachment 写入 xcresult，并在设了 UI_SCREENSHOT_DIR 时
    /// 同时写成 PNG 到已知目录（便于 Artifact 单独下载比对，不依赖从 .xcresult 导出）。
    func attachScreenshot(named name: String) {
        guard app.state == .runningForeground else {
            print("attachScreenshot[\(name)]: skipped, app not runningForeground")
            return
        }
        let screenshot = app.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)

        // 截图落盘目录：优先 UI_SCREENSHOT_DIR（由 scheme Test 动作注入，CI 下即 ios/build/screenshots）；
        // 若 env 缺失（个别环境不会转发），回退到 <CWD>/build/screenshots 兜底。
        let dir: String
        if let envDir = ProcessInfo.processInfo.environment["UI_SCREENSHOT_DIR"], !envDir.isEmpty {
            dir = envDir
        } else {
            let cwd = FileManager.default.currentDirectoryPath
            dir = (cwd as NSString).appendingPathComponent("build/screenshots")
            print("attachScreenshot[\(name)]: UI_SCREENSHOT_DIR unset, fallback CWD -> \(dir)")
        }
        let fm = FileManager.default
        do {
            try fm.createDirectory(at: URL(fileURLWithPath: dir), withIntermediateDirectories: true)
            let url = URL(fileURLWithPath: dir).appendingPathComponent("\(name).png")
            try screenshot.pngRepresentation.write(to: url)
            print("attachScreenshot[\(name)]: wrote \(url.path)")
        } catch {
            print("attachScreenshot[\(name)]: write FAILED \(error.localizedDescription) -> \(dir)")
        }
    }
}
