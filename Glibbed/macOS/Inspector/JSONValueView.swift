//
//  JSONValueView.swift
//

import SwiftUI
import GLBKit

/// Collapsible read-only renderer for a `JSONValue` tree. Recurses via a child
/// `JSONNodeView` so SwiftUI's opaque-type inference doesn't see a self-referential
/// `some View` return type.
struct JSONValueView: View {

    let value: JSONValue
    let label: String?

    init(value: JSONValue, label: String? = nil) {
        self.value = value
        self.label = label
    }

    var body: some View {
        JSONNodeView(value: value, key: label)
    }
}

private struct JSONNodeView: View {

    let value: JSONValue
    let key: String?

    var body: some View {
        switch value {
        case .null:           leaf(text: "null", color: .secondary)
        case .bool(let b):    leaf(text: String(b), color: .accentColor)
        case .int(let i):     leaf(text: String(i), color: .accentColor)
        case .double(let d):  leaf(text: String(d), color: .accentColor)
        case .string(let s):  leaf(text: "\"\(s)\"", color: .green)
        case .array(let a):
            DisclosureGroup(arrayLabel(a)) {
                ForEach(Array(a.enumerated()), id: \.offset) { _, child in
                    JSONNodeView(value: child, key: nil)
                }
            }
            .font(.system(.body, design: .monospaced))
        case .object(let o):
            DisclosureGroup(objectLabel(o)) {
                ForEach(Array(o.keys), id: \.self) { k in
                    JSONNodeView(value: o[k] ?? .null, key: k)
                }
            }
            .font(.system(.body, design: .monospaced))
        }
    }

    private func leaf(text: String, color: Color) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            if let k = key {
                Text("\(k):").foregroundStyle(.secondary)
            }
            Text(text).foregroundStyle(color)
            Spacer(minLength: 0)
        }
        .font(.system(.body, design: .monospaced))
        .padding(.leading, 4)
    }

    private func arrayLabel(_ a: [JSONValue]) -> String {
        if let k = key { return "\(k): [\(a.count) items]" }
        return "[\(a.count) items]"
    }

    private func objectLabel(_ o: JSONObject) -> String {
        if let k = key { return "\(k): {\(o.count) keys}" }
        return "{\(o.count) keys}"
    }
}
