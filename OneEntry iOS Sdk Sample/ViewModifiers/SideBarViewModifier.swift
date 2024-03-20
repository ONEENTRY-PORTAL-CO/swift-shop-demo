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
    
    func body(content: Content) -> some View {
        content
            .disabled(sideModel.direction != nil)
            .clipShape(RoundedRectangle(cornerRadius: sideModel.isActive ?  25 : 0))
            .ignoresSafeArea(sideModel.isActive ? .keyboard : .all)
            .animation(.default, value: sideModel.isActive)
            .gesture(sideModel.gesture)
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
    }
}

#Preview {
    TabView {
        Text("Home")
            .tabItem {
                Label("Home", systemImage: "house")
            }
        
        Text("Settings")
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
