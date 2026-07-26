import AVFoundation
import UIKit

/// 扫码能力抽象。业务层（ScannerViewController / 页面）只依赖协议，
/// 真机与 UI 测试使用不同实现，从而把“摄像头成像”与“业务状态机”解耦。
///
/// 设计依据（评审意见 #9）：
///   - 不把 `xcrun simctl io booted simulatecapture` 当作既定能力写入验收基线；
///     该命令是否可用取决于具体 Xcode/Simulator 版本，不可靠。
///   - 改为协议化：真机走 AVFoundation；UI 测试 / CI 通过启动参数 `-uiBarcodeFixture:<code>`
///     注入固定结果，验证“扫码后页面与业务状态机”，真实成像/暗光/对焦继续由 TestFlight 真机验收。
protocol BarcodeScanning: AnyObject {
    /// 扫描到码时回调（主线程）
    var onCode: ((String) -> Void)? { get set }
    /// 摄像头预览层（无摄像头时为 nil）
    var previewLayer: CALayer? { get }
    func start()
    func stop()
}

/// 真机实现：基于 AVFoundation 摄像头。
final class AVFoundationBarcodeScanner: NSObject, BarcodeScanning {
    var onCode: ((String) -> Void)?
    private let session = AVCaptureSession()
    private let metadataDelegate: AVCaptureMetadataOutputObjectsDelegate

    var previewLayer: CALayer? {
        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        return layer
    }

    init(delegate: AVCaptureMetadataOutputObjectsDelegate) {
        self.metadataDelegate = delegate
        super.init()
        configure()
    }

    private func configure() {
        guard let device = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: device) else { return }
        if session.canAddInput(input) { session.addInput(input) }

        let output = AVCaptureMetadataOutput()
        if session.canAddOutput(output) { session.addOutput(output) }
        output.setMetadataObjectsDelegate(metadataDelegate, queue: .main)
        output.metadataObjectTypes = [.qr, .ean8, .ean13, .code128]
    }

    func start() { if !session.isRunning { session.startRunning() } }
    func stop() { if session.isRunning { session.stopRunning() } }
}

/// 注入实现：UI 测试 / CI 使用，不经过摄像头，start() 时直接回调固定结果。
/// 用于验证“扫码 → 后续业务状态机”，而把真实成像质量留给 TestFlight 真机验收。
final class FixtureBarcodeScanner: BarcodeScanning {
    var onCode: ((String) -> Void)?
    let fixtureCode: String
    var previewLayer: CALayer? { nil }

    init(fixtureCode: String) { self.fixtureCode = fixtureCode }

    func start() {
        onCode?(fixtureCode)
    }
    func stop() {}
}

/// 工厂：根据启动参数决定实现。
/// 当进程参数含 `-uiBarcodeFixture:<code>` 时返回注入实现，否则返回真机实现。
enum BarcodeScannerFactory {
    static func make(
        delegate: AVCaptureMetadataOutputObjectsDelegate,
        arguments: [String] = CommandLine.arguments
    ) -> BarcodeScanning {
        if let code = arguments.lazy.compactMap({ arg -> String? in
            guard arg.hasPrefix("-uiBarcodeFixture:") else { return nil }
            return String(arg.dropFirst("-uiBarcodeFixture:".count))
        }).first {
            return FixtureBarcodeScanner(fixtureCode: code)
        }
        return AVFoundationBarcodeScanner(delegate: delegate)
    }
}
