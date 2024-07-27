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
    @Published private(set) var phone: Int?
    @Published private(set) var formattedPhone = ""
    @Published private(set) var unformattedPhone = "79777179540"
    
    private var cancellable: Set<AnyCancellable> = []
    
    var value: Binding<String> {
        Binding(
            get: { self.formattedPhone },
            set: { self.unformattedPhone = $0 }
        )
    }
    
    private var phoneFormatPublisher: AnyPublisher<String, Never> {
        $unformattedPhone
            .debounce(for: 0.2, scheduler: RunLoop.main)
            .removeDuplicates()
            .eraseToAnyPublisher()
    }
    
    init(_ mask: String = "+X (XXX) XXX-XXXX") {
        phoneFormatPublisher
            .map { self.format(with: mask, phone: $0) }
            .assign(to: \.formattedPhone, on: self)
            .store(in: &cancellable)
        
        phoneFormatPublisher
            .map { phone in
                let components = phone.components(separatedBy: .decimalDigits.inverted)
                
                return Int(components.joined())
            }
            .assign(to: \.phone, on: self)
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
