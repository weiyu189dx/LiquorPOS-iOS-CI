import AVFoundation
import SwiftUI

struct BarcodeScannerView: UIViewControllerRepresentable {
    final class Coordinator: NSObject, AVCaptureMetadataOutputObjectsDelegate {
        let parent: BarcodeScannerView

        init(parent: BarcodeScannerView) {
            self.parent = parent
        }

        func metadataOutput(
            _ output: AVCaptureMetadataOutput,
            didOutput metadataObjects: [AVMetadataObject],
            from connection: AVCaptureConnection
        ) {
            guard
                let object = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
                let value = object.stringValue
            else { return }
            parent.onCode(value)
        }
    }

    let onCode: (String) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIViewController(context: Context) -> ScannerViewController {
        ScannerViewController(coordinator: context.coordinator)
    }

    func updateUIViewController(_ uiViewController: ScannerViewController, context: Context) {}
}

final class ScannerViewController: UIViewController {
    private let coordinator: BarcodeScannerView.Coordinator
    private var scanner: BarcodeScanning?

    init(coordinator: BarcodeScannerView.Coordinator) {
        self.coordinator = coordinator
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black

        // 按启动参数选择真机或注入实现（详见 BarcodeScanning.swift）
        let scanner = BarcodeScannerFactory.make(delegate: coordinator)
        self.scanner = scanner
        scanner.onCode = { [weak self] code in
            self?.coordinator.parent.onCode(code)
        }
        if let layer = scanner.previewLayer {
            layer.frame = view.layer.bounds
            view.layer.addSublayer(layer)
        }
        scanner.start()
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        scanner?.stop()
    }
}
