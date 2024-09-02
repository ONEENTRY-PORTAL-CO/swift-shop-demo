//
//  TabItem.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 9/2/24.
//

import SwiftUI

protocol TabItem: CaseIterable, Hashable, Identifiable {
    associatedtype Label: View
    
    @ViewBuilder
    var label: Label { get }
}
