import AppKit
import Combine
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let model = AppModel()
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let toggleItem = NSMenuItem(
        title: "Clique secundário no lado direito", action: #selector(toggle), keyEquivalent: "")
    private var window: NSWindow?
    private var observer: AnyCancellable?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let menu = NSMenu()
        menu.delegate = self
        menu.addItem(toggleItem)
        menu.addItem(.separator())
        menu.addItem(withTitle: "Ajustes…", action: #selector(showSettings), keyEquivalent: ",")
        menu.addItem(withTitle: "Sair do ClickFix",
                     action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        statusItem.menu = menu

        observer = model.$enabled.sink { [weak self] enabled in
            let image = NSImage(systemSymbolName: enabled ? "computermouse.fill" : "computermouse",
                                accessibilityDescription: enabled ? "ClickFix ligado" : "ClickFix desligado")
            self?.statusItem.button?.image = image
        }

        // Mostra a janela só na primeira vez; depois o app abre em silêncio.
        if !UserDefaults.standard.bool(forKey: "launchedBefore") {
            UserDefaults.standard.set(true, forKey: "launchedBefore")
            showSettings()
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        showSettings()
        return false
    }

    // A pessoa pode ter mudado os Itens de Início nos Ajustes do Sistema.
    func applicationDidBecomeActive(_ notification: Notification) { model.refreshLogin() }

    func applicationWillTerminate(_ notification: Notification) { model.restoreSystemChoice() }

    func menuWillOpen(_ menu: NSMenu) { toggleItem.state = model.enabled ? .on : .off }

    @objc private func toggle() { model.enabled.toggle() }

    @objc private func showSettings() {
        if window == nil {
            let window = NSWindow(contentViewController: NSHostingController(
                rootView: SettingsView(model: model)))
            window.title = "ClickFix"
            window.styleMask = [.titled, .closable]
            window.isReleasedWhenClosed = false
            window.center()
            self.window = window
        }
        model.refreshLogin()
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
