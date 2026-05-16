//
//  RenameField.swift
//

import SwiftUI

/// A reusable text field that commits a new name on Enter or focus loss.
struct RenameField: View {

    let placeholder: String
    @State private var text: String
    @FocusState private var focused: Bool
    let original: String?
    let commit: (String?) -> Void

    init(placeholder: String, value: String?, commit: @escaping (String?) -> Void) {
        self.placeholder = placeholder
        self.original = value
        self._text = State(initialValue: value ?? "")
        self.commit = commit
    }

    var body: some View {
        TextField(placeholder, text: $text)
            .focused($focused)
            .textFieldStyle(.roundedBorder)
            .onSubmit { commitIfChanged() }
            .onChange(of: focused) { _, isFocused in
                if !isFocused { commitIfChanged() }
            }
    }

    private func commitIfChanged() {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let newValue: String? = trimmed.isEmpty ? nil : trimmed
        if newValue != original {
            commit(newValue)
        }
    }
}
