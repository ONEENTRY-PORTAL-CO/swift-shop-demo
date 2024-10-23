//
//  PhoneViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 21.07.2024.
//

import Foundation
import Combine
import SwiftUI

@MainActor
class PhoneViewModel: ObservableObject {
    @Published var formattedPhone = ""
    
    var unformattedPhone: String {
        formattedPhone.filter { !" ()-".contains($0) }
    }
    
    private var cancellable: Set<AnyCancellable> = []
    
    init(_ mask: String = "+X (XXX) XXX-XXXX") {
        $formattedPhone
            .debounce(for: 0.2, scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] phone in
                guard let self else { return }
                
                formattedPhone = format(with: mask, phone: phone)
            }
            .store(in: &cancellable)
    }
    
    private func format(with mask: String, phone: String) -> String {
        let numbers = phone.replacingOccurrences(of: "[^0-9]", with: "", options: .regularExpression)
        var result = ""
        var index = numbers.startIndex // numbers iterator

        // iterate over the mask characters until the iterator of numbers ends
        for ch in mask where index < numbers.endIndex {
            if ch == "X" {
                // mask requires a number in this place, so take the next one
                result.append(numbers[index])

                // move numbers iterator to the next index
                index = numbers.index(after: index)

            } else {
                result.append(ch) // just append a mask character
            }
        }
        return result
    }
}
