import AppKit
import Foundation
import SwiftUI

enum UUIDURLDefaults {
    static let enabledKey = "copyUUIDURL.enabled"
    static let prefixKey = "copyUUIDURL.prefix"
}

enum UUIDURL {
    static func string(for uuid: UUID) -> String {
        base64URL(for: uuid)
    }

    static func base64URL(for uuid: UUID) -> String {
        let data = withUnsafeBytes(of: uuid.uuid) { Data($0) }
        return data.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    static func uuid(fromBase64URL value: String) -> UUID? {
        var base64 = value.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        let remainder = base64.count % 4
        if remainder != 0 {
            base64 += String(repeating: "=", count: 4 - remainder)
        }
        guard let data = Data(base64Encoded: base64), data.count == 16 else { return nil }
        let bytes = [UInt8](data)
        return UUID(uuid: (bytes[0], bytes[1], bytes[2], bytes[3],
                           bytes[4], bytes[5], bytes[6], bytes[7],
                           bytes[8], bytes[9], bytes[10], bytes[11],
                           bytes[12], bytes[13], bytes[14], bytes[15]))
    }

    static func copyValue(prefix: String, uuid: UUID) -> String {
        prefix.trimmingCharacters(in: .whitespacesAndNewlines) + string(for: uuid)
    }

    static func copyToPasteboard(_ value: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(value, forType: .string)
    }
}

struct CopyURLMenuItem: View {
    let uuid: UUID

    @AppStorage(UUIDURLDefaults.enabledKey) private var enabled = false
    @AppStorage(UUIDURLDefaults.prefixKey) private var prefix = ""

    var body: some View {
        Group {
            Divider()
            if enabled {
                Button("Copy URL") {
                    UUIDURL.copyToPasteboard(UUIDURL.copyValue(prefix: prefix, uuid: uuid))
                }
            }
        }
    }
}
