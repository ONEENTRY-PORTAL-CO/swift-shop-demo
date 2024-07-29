//
//  Validators.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 26.07.2024.
//

import Foundation

extension String {
    var isValidEmail: Bool {
        let regEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let predicate = NSPredicate(format:"SELF MATCHES %@", regEx)
        
        return predicate.evaluate(with: self)
    }
    
    var isValidPhone: Bool {
        let regEx = "^[+]?[0-9]*[ -]?[(]?[0-9]{1,4}[)]?[0-9 -]*$"
        let predicate = NSPredicate(format: "SELF MATCHES %@", regEx)
        
        return predicate.evaluate(with: self)
    }
}
