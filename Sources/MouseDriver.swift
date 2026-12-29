import Foundation
import IOKit

/// Fala com o driver da Apple (classe AppleHIDMouse), que atende o Mighty Mouse com fio.
/// O driver troca os botões dentro do kernel, antes de qualquer app ver o clique.
/// Por isso a função do lado direito é mudada nele, e não interceptando eventos.
enum MouseDriver {
    static let primaryClick = 1
    static let secondaryClick = 2

    /// Valor que o próprio macOS guardou para o lado direito.
    static var systemChoice: Int {
        UserDefaults(suiteName: "com.apple.driver.AppleHIDMouse")?
            .object(forKey: "Button2") as? Int ?? primaryClick
    }

    /// Aplica a função a todos os mouses compatíveis.
    /// Devolve quantos existem e quantos ficaram com o valor pedido.
    static func setRightSide(_ action: Int) -> (found: Int, applied: Int) {
        var iterator: io_iterator_t = 0
        guard IOServiceGetMatchingServices(
            kIOMainPortDefault, IOServiceMatching("AppleHIDMouse"), &iterator) == KERN_SUCCESS
        else { return (0, 0) }
        defer { IOObjectRelease(iterator) }

        var found = 0, applied = 0
        while case let service = IOIteratorNext(iterator), service != 0 {
            defer { IOObjectRelease(service) }
            found += 1
            if rightSide(of: service) != action {
                IORegistryEntrySetCFProperties(service, ["Button2": action] as CFDictionary)
            }
            if rightSide(of: service) == action { applied += 1 }
        }
        return (found, applied)
    }

    private static func rightSide(of service: io_service_t) -> Int? {
        IORegistryEntryCreateCFProperty(service, "Button2" as CFString, kCFAllocatorDefault, 0)?
            .takeRetainedValue() as? Int
    }
}
