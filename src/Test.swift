import UIKit
import ObjectiveC

final class InjectedHUD {

    static let shared = InjectedHUD()

    private var window: UIWindow?

    func show() {
        guard let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first else {
            return
        }

        let hudWindow = UIWindow(windowScene: scene)
        hudWindow.frame = CGRect(x: 30, y: 150, width: 160, height: 60)
        hudWindow.windowLevel = .alert + 1

        let controller = UIViewController()
        controller.view.backgroundColor = .systemBlue
        controller.view.layer.cornerRadius = 12

        let button = UIButton(type: .system)
        button.setTitle("+10 Taps", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.frame = controller.view.bounds
        button.autoresizingMask = [.flexibleWidth, .flexibleHeight]

        button.addAction(
            UIAction { _ in
                self.invokeHostMethod()
            },
            for: .touchUpInside
        )

        controller.view.addSubview(button)

        hudWindow.rootViewController = controller
        hudWindow.isHidden = false

        window = hudWindow
    }

    private func invokeHostMethod() {
        guard let app = UIApplication.shared.delegate,
              let controller = app.window??.rootViewController else {
            return
        }

        let selector = NSSelectorFromString("addTapsFromHUD:")

        guard controller.responds(to: selector) else {
            print("[HUD] Host method not found")
            return
        }

        controller.perform(
            selector,
            with: NSNumber(value: 10)
        )
    }
}
