import Foundation
import ServiceManagement

@MainActor
final class AppModel: ObservableObject {
    enum MouseStatus { case missing, failed, ready }

    @Published private(set) var mouse = MouseStatus.missing
    @Published private(set) var login = SMAppService.mainApp.status
    @Published private(set) var loginError: String?
    @Published var enabled: Bool {
        didSet {
            UserDefaults.standard.set(enabled, forKey: "enabled")
            apply()
        }
    }

    private var timer: Timer?

    init() {
        UserDefaults.standard.register(defaults: ["enabled": true])
        enabled = UserDefaults.standard.bool(forKey: "enabled")
        apply()
        // O macOS volta ao ajuste dele quando o mouse é reconectado; reaplicamos em seguida.
        let timer = Timer(timeInterval: 3, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.apply() }
        }
        timer.tolerance = 1
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    private func apply() {
        let result = MouseDriver.setRightSide(
            enabled ? MouseDriver.secondaryClick : MouseDriver.primaryClick)
        let status: MouseStatus = result.found == 0 ? .missing
            : result.applied == result.found ? .ready : .failed
        if status != mouse { mouse = status }
    }

    /// Ao sair, o mouse volta ao ajuste do macOS.
    func restoreSystemChoice() {
        timer?.invalidate()
        _ = MouseDriver.setRightSide(MouseDriver.systemChoice)
    }

    // MARK: Abrir com o Mac

    /// O item de início guarda o caminho do app; fora de Aplicativos ele se perderia.
    let isInstalled = Bundle.main.bundlePath.hasPrefix("/Applications/")
        || Bundle.main.bundlePath.hasPrefix(NSHomeDirectory() + "/Applications/")

    var opensAtLogin: Bool { login == .enabled || login == .requiresApproval }

    func refreshLogin() { login = SMAppService.mainApp.status }

    func setOpensAtLogin(_ on: Bool) {
        loginError = nil
        do {
            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        } catch {
            loginError = error.localizedDescription
        }
        refreshLogin()
    }
}
