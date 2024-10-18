//
//  Cart.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 31.07.2024.
//

import Foundation

struct Cart: Hashable {
    typealias DictionaryType = [AnyProduct : Int]
    
    var products = DictionaryType()
    
    init(_ products: DictionaryType = DictionaryType()) {
        self.products = products
    }
    
    var totalPrice: Double {
        products.reduce(into: 0) { result, item in
            result += item.key.price * Double(item.value)
        }
    }
    
    var quantity: Int {
        products.reduce(into: 0) { result, item in
            result += item.value
        }
    }
}

extension Cart: Collection {
    typealias Index = DictionaryType.Index
    typealias Element = DictionaryType.Element
    
    var startIndex: Index {
        products.startIndex
    }
    
    var endIndex: Index {
        products.endIndex
    }
    
    subscript(position: Index) -> Element {
        get {
            products[position]
        }
    }
    
    func index(after i: Index) -> Index {
        products.index(after: i)
    }
}

extension Cart {
    var tupled: [(product: AnyProduct, quantity: Int)] {
        products.map { ($0, $1) }
    }
    
    subscript(_ product: AnyProduct) -> Int {
        get {
            products[product] ?? 0
        }
        
        set {
            if newValue > 0 {
                products[product] = newValue
            } else {
                products.removeValue(forKey: product)
            }
        }
    }
    
    mutating func removeAll() {
        products.removeAll()
    }
}
