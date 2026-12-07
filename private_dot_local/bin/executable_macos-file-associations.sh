#!/bin/sh

if [ "$#" -ne 1 ] || [ -z "$1" ]; then
    printf 'Usage: %s FILE\n' "${0##*/}" >&2
    exit 2
fi

exec /usr/bin/swift -suppress-warnings - "$1" <<'SWIFT'
import Foundation
import CoreServices
import UniformTypeIdentifiers

let path = CommandLine.arguments[1]
let file = URL(fileURLWithPath: path)
let type: UTType?
if FileManager.default.fileExists(atPath: path) {
    type = try? file.resourceValues(forKeys: [.contentTypeKey]).contentType
} else {
    let ext = file.pathExtension
    type = ext.isEmpty ? nil : UTType(filenameExtension: ext)
}

guard let type else {
    fputs("Cannot determine the file type for \(path)\n", stderr)
    exit(1)
}

print("type\t\(type.identifier)")
for (name, role): (String, LSRolesMask) in [("viewer", .viewer), ("editor", .editor)] {
    let handler = LSCopyDefaultRoleHandlerForContentType(type.identifier as CFString, role)
    let bundleID = handler.map { $0.takeRetainedValue() as String }
    print("\(name)\t\(bundleID ?? "—")")
}
SWIFT
