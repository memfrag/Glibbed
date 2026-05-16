//
//  AnyCodingKey.swift
//

import Foundation

/// A `CodingKey` that accepts any string. Used to capture unknown JSON keys.
struct AnyCodingKey: CodingKey, Hashable {

    let stringValue: String
    let intValue: Int?

    init(stringValue: String) {
        self.stringValue = stringValue
        self.intValue = nil
    }

    init?(intValue: Int) {
        self.stringValue = String(intValue)
        self.intValue = intValue
    }

    init(_ string: String) {
        self.stringValue = string
        self.intValue = nil
    }
}
