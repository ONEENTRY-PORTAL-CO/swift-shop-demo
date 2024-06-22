//
//  SideBarViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 18.03.2024.
//

import Foundation
import Combine
import SwiftUI

enum GestureDirection {
    case left, right
}

final class SideBarViewModel: ObservableObject {
    @Published var isActive = false
    
    @Published var width: CGFloat = 250
    @Published var x: CGFloat = .zero
    
    @Published private(set) var direction: GestureDirection? = nil
    @Published private(set) var progress: CGFloat = .zero
    @Published private(set) var transferOver = true
    @Published private var position: CGFloat = .zero
    
    private var cancellable: Set<AnyCancellable> = []        
    
    init() {
        self.isActive = isActive
                        
        $x
            .receive(on: RunLoop.main)
            .sink {
                let progress = $0 / self.width
                
                self.progress = max(0, min(1, progress))                
                self.transferOver = $0 == self.width || $0 == 0
            }
            .store(in: &cancellable)
        
        $position
            .receive(on: RunLoop.main)
            .filter { (0...self.width).contains($0) }
            .removeDuplicates()
            .sink { value in
                withAnimation {
                    self.x = value
                }
            }
            .store(in: &cancellable)
        
        $isActive
            .receive(on: RunLoop.main)
            .sink {
                self.position = $0 ? self.width : 0
                self.direction = nil
            }
            .store(in: &cancellable)
    }
    
    var gesture: some Gesture {
        let distanceRestriction: CGFloat = 50
        
        return DragGesture(minimumDistance: distanceRestriction)
            .onChanged { value in
                let width = value.translation.width
                
                guard abs(width) >= distanceRestriction else { return }
                
                if self.direction == nil {
                    self.direction = width > 0 ? .right : .left
                }
                
                self.position = switch self.direction {
                    case .left where self.isActive:
                        self.width + width
                    case .right where !self.isActive:
                        width
                    default:
                        self.position
                }
            }
            .onEnded { value in
                let condition = self.position > self.width / 2
                
                self.isActive = condition
                self.direction = nil
            }
    }
}
