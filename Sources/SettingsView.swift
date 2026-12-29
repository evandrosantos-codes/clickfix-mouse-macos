import ServiceManagement
import SwiftUI

struct SettingsView: View {
    @ObservedObject var model: AppModel

    var body: some View {
        Form {
            Section {
                Toggle(isOn: $model.enabled) {
                    Text("Clique secundário no lado direito")
                    Text("Desligado, os dois lados fazem o clique comum.")
                }
                status
            }
            Section {
                Toggle("Abrir com o Mac", isOn: Binding(
                    get: { model.opensAtLogin }, set: { model.setOpensAtLogin($0) }))
                    .disabled(!model.isInstalled && !model.opensAtLogin)
                if !model.isInstalled {
                    note("Para usar esta opção, mova o ClickFix para a pasta Aplicativos.")
                } else if model.login == .requiresApproval {
                    HStack {
                        note("Falta autorizar o ClickFix nos Itens de Início.")
                        Spacer()
                        Button("Abrir Ajustes") { SMAppService.openSystemSettingsLoginItems() }
                    }
                }
                if let error = model.loginError {
                    note("Não foi possível mudar esta opção: \(error)")
                }
            }
            Section {
                LabeledContent("Desenvolvido por", value: "@nanostudio")
            }
        }
        .formStyle(.grouped)
        .frame(width: 400)
        .fixedSize()
    }

    @ViewBuilder private var status: some View {
        switch model.mouse {
        case .ready:
            Label("Mouse conectado", systemImage: "checkmark.circle.fill")
                .foregroundStyle(.secondary)
        case .missing:
            Label("Nenhum mouse compatível. Conecte o Apple Mouse com fio.",
                  systemImage: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
        case .failed:
            Label("O mouse não aceitou o ajuste. Desconecte e conecte o cabo.",
                  systemImage: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
        }
    }

    private func note(_ text: String) -> some View {
        Text(text).font(.callout).foregroundStyle(.secondary)
    }
}
