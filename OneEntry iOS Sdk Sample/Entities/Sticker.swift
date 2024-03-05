//
//  Sticker.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 01.03.2024.
//

import Foundation
import OneEntry

struct Sticker {
    var title: String
    var icon: URL?
}

extension Sticker {
    init?(from list: OneEntryList) {
        self.title = list.title
    }
}
