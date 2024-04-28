//
//  Paginate.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 28.04.2024.
//

import SwiftUI

extension View {
    @ViewBuilder
    func paginate(operation: @Sendable @escaping () async -> Void) -> some View {
        self
            .onAppear {
                Task(operation: operation)
            }
    }
}
