//
//  Double+isInteger.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/7/24.
//

import Foundation

extension Double {
    var isInteger: Bool {
        rounded() == self
    }
}
