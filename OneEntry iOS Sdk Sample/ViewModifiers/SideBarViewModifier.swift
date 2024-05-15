//
//  SideBarViewModifier.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 18.03.2024.
//

import SwiftUI

extension View {
    @ViewBuilder
    func navigationInsert<Side: View>(isActive: Binding<Bool>, @ViewBuilder side: @escaping () -> Side) -> some View {
        self
            .modifier(SideBarViewModifier(isActive: isActive, side: side))
    }
}

struct SideBarViewModifier<Side: View>: ViewModifier {
    @Binding var isActive: Bool
    @ViewBuilder var side: () -> Side
    
    @StateObject var sideModel = SideBarViewModel()
    
    @Environment(\.scenePhase) var phase
    
    func body(content: Content) -> some View {
        let rect = RoundedRectangle(cornerRadius: sideModel.isActive ?  25 : 0)
        
        content
            .disabled(sideModel.direction != nil)
            .overlay {
                Color.primary.colorInvert()
                    .ignoresSafeArea()
                    .overlay(alignment: .topLeading) {
                        Button {
                            sideModel.isActive = false
                            print("tap")
                        } label: {
                            Image(systemName: "xmark")
                                .resizable()
                                .scaledToFit()
                        }
                        .frame(width: 20, height: 20)
                        .padding()
                    }
                    .animation(.default) { view in
                        view
                            .opacity(sideModel.progress)
                    }
            }
            .clipShape(rect)
            .gesture(sideModel.gesture)
            .ignoresSafeArea(sideModel.isActive ? .keyboard : .all)
            .shadow(color: .primary.opacity(0.2), radius: 10)
            .animation(.default, value: sideModel.isActive)
            .offset(x: sideModel.x)
            .background(alignment: .leading) {
                side()
                    .size { size in
                        sideModel.width = size.width
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)                    
                    .disabled(sideModel.direction != nil)
            }
            .onReceive(sideModel.$isActive) { status in
                if status != isActive {
                    isActive = status
                }
            }
            .onChange(of: isActive) {
                sideModel.isActive = isActive
            }
            .onAppear {
                sideModel.isActive = isActive
            }
            .onChange(of: phase) { _, _ in
                let background = phase == .background || phase == .inactive
                let transferOver = sideModel.transferOver
                
                guard background, !transferOver else { return }
                
                sideModel.isActive = false
            }
    }
}

#Preview {
    TabView {
        Color.blue
            .ignoresSafeArea()
            .tabItem {
                Label("Home", systemImage: "house")
            }
        
        Color.pink
            .ignoresSafeArea()
            .tabItem {
                Label("Person", systemImage: "person")
            }
    }
    .navigationInsert(isActive: .constant(false)) {
        Text("Side menu")
            .padding()
            .frame(maxWidth: 300, maxHeight: .infinity, alignment: .leading)
            .background(ignoresSafeAreaEdges: .all)
    }
}
