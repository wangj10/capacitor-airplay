import Foundation
import AVKit
import UIKit

public enum AirPlayError: LocalizedError, Equatable {
    case pickerAlreadyActive
    case presentationUnavailable
    case pickerButtonUnavailable

    public var errorDescription: String? {
        switch self {
        case .pickerAlreadyActive:
            return "The AirPlay picker is already being presented."
        case .presentationUnavailable:
            return "AirPlay picker could not be presented because no active iOS view is available."
        case .pickerButtonUnavailable:
            return "AirPlay picker could not be opened using the current iOS route picker configuration."
        }
    }
}

@objc public class AirPlay: NSObject {
    private var activeRoutePickerView: AVRoutePickerView?
    private var cleanupWorkItem: DispatchWorkItem?

    public override init() {
        super.init()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleApplicationDidEnterBackground),
            name: UIApplication.didEnterBackgroundNotification,
            object: nil
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        cleanup()
    }

    public func isAvailable(from viewController: UIViewController?) -> Bool {
        guard let viewController else {
            return false
        }

        _ = viewController.view
        return viewController.view.window != nil
    }

    public func hide() {
        if Thread.isMainThread {
            cleanup()
        } else {
            DispatchQueue.main.async { [weak self] in
                self?.cleanup()
            }
        }
    }

    public func show(from viewController: UIViewController?, completion: @escaping (Result<Void, AirPlayError>) -> Void) {
        let presentPicker = {
            guard let viewController else {
                completion(.failure(.presentationUnavailable))
                return
            }

            _ = viewController.view

            // Cold-start tolerance: the host view may not be attached to a
            // window yet when JS fires show() right after launch. Poll the
            // main run loop briefly instead of failing the whole entry.
            let deadline = Date().addingTimeInterval(1.5)
            while viewController.view.window == nil && Date() < deadline {
                RunLoop.main.run(until: Date().addingTimeInterval(0.1))
            }

            guard viewController.view.window != nil else {
                completion(.failure(.presentationUnavailable))
                return
            }

            guard self.activeRoutePickerView == nil else {
                completion(.failure(.pickerAlreadyActive))
                return
            }

            // Present the route picker as a visible, centered overlay button.
            // Triggering the private internal button via sendActions stopped
            // opening the route sheet on recent iOS versions, and the public
            // API has no programmatic presentation, so the reliable path is a
            // user-visible AVRoutePickerView that the user taps directly.
            let side: CGFloat = 220
            let containerFrame = viewController.view.bounds
            let routePickerView = AVRoutePickerView(
                frame: CGRect(
                    x: containerFrame.midX - side / 2,
                    y: containerFrame.midY - side / 2,
                    width: side,
                    height: side
                )
            )
            routePickerView.backgroundColor = UIColor.black.withAlphaComponent(0.75)
            routePickerView.layer.cornerRadius = 16
            routePickerView.tintColor = .white
            routePickerView.activeTintColor = .systemBlue
            routePickerView.prioritizesVideoDevices = false
            routePickerView.autoresizingMask = [.flexibleLeftMargin, .flexibleRightMargin, .flexibleTopMargin, .flexibleBottomMargin]

            viewController.view.addSubview(routePickerView)
            self.activeRoutePickerView = routePickerView

            completion(.success(()))
        }

        if Thread.isMainThread {
            presentPicker()
        } else {
            DispatchQueue.main.async(execute: presentPicker)
        }
    }

    @objc private func handleApplicationDidEnterBackground() {
        cleanup()
    }

    func cleanup() {
        cleanupWorkItem?.cancel()
        cleanupWorkItem = nil
        activeRoutePickerView?.removeFromSuperview()
        activeRoutePickerView = nil
    }

    private func scheduleCleanup() {
        cleanupWorkItem?.cancel()

        let workItem = DispatchWorkItem { [weak self] in
            self?.cleanup()
        }

        cleanupWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 1, execute: workItem)
    }

    private func findRoutePickerControl(in view: UIView) -> UIControl? {
        if let control = view as? UIControl {
            return control
        }

        for subview in view.subviews {
            if let control = findRoutePickerControl(in: subview) {
                return control
            }
        }

        return nil
    }
}
