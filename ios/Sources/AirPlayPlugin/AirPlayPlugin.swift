import Foundation
import Capacitor

@objc(AirPlayPlugin)
public class AirPlayPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "AirPlayPlugin"
    public let jsName = "AirPlay"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "show", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "hide", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "isAvailable", returnType: CAPPluginReturnPromise)
    ]

    private let implementation = AirPlay()

    @objc func show(_ call: CAPPluginCall) {
        // Detailed diagnostics: surface WHY the picker cannot present, not just
        // that it failed (bridge viewController nil, view not in a window yet,
        // or a previous overlay still active). All paths print to Xcode console.
        guard let viewController = bridge?.viewController else {
            print("[AirPlayPlugin] show FAILED: bridge.viewController is nil — Capacitor bridge did not attach a host view controller (cold start?)")
            call.reject("AirPlay picker could not be presented: no bridge view controller.")
            return
        }

        _ = viewController.view

        guard viewController.view.window != nil else {
            print("[AirPlayPlugin] show FAILED: bridge view controller's view is not attached to a window yet — isViewLoaded=\(viewController.isViewLoaded), scene=\(viewController.view.window?.windowScene?.activationState.rawValue ?? -1) (0=unattached 1=foregroundActive 2=foregroundInactive 3=background)")
            call.reject("AirPlay picker could not be presented: host view is not in a window yet.")
            return
        }

        implementation.show(from: viewController) { result in
            switch result {
            case .success:
                print("[AirPlayPlugin] show OK: route picker overlay added to \(type(of: viewController)) view (window: \(viewController.view.window != nil))")
                call.resolve()
            case .failure(let error):
                print("[AirPlayPlugin] show FAILED: \(error.localizedDescription)")
                call.reject(error.localizedDescription)
            }
        }
    }

    @objc func isAvailable(_ call: CAPPluginCall) {
        let resolveAvailability = {
            call.resolve([
                "available": self.implementation.isAvailable(from: self.bridge?.viewController)
            ])
        }

        if Thread.isMainThread {
            resolveAvailability()
        } else {
            DispatchQueue.main.async(execute: resolveAvailability)
        }
    }

    @objc func hide(_ call: CAPPluginCall) {
        implementation.hide()
        call.resolve()
    }
}
