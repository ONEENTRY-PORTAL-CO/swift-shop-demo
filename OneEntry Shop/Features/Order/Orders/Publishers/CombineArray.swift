//
//  CombineArray.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/30/24.
//

import Foundation
import Combine

extension Array where Element: Publisher {
    func combine() -> AnyPublisher<[Element.Output], Element.Failure> {
        let initial = AnyPublisher(self[0].map { [$0] })
        
        return self
            .dropFirst()
            .reduce(into: initial) { res, b in
                res = res.combineLatest(b) { i1, i2 in
                    return i1 + [i2]
                }
                .eraseToAnyPublisher()
            }
    }
}
