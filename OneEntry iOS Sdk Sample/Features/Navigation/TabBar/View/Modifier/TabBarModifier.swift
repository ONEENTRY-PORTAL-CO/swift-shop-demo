//
//  TabBarModifier.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 9/2/24.
//

import SwiftUI

extension View {
    func tabBarInsert<T: TabItem>(selection: Binding<T>, pinned: Binding<T>) -> some View {
        self
            .modifier(TabBarModifier(selection: selection, pinned: pinned))
    }
}

struct TabBarModifier<T: TabItem>: ViewModifier {
    @Binding var selection: T
    @Binding var pinned: T
    
    @State private var visible = true
    @State private var size: CGSize = .zero
    
    var allCases: [T] {
        var allCases = Array(T.allCases)
        
        if let index = allCases.firstIndex(of: pinned), allCases.count > 5 {
            allCases.swapAt(index, allCases.prefix(5).count - 1)
        }
        
        return allCases
    }
    
    func body(content: Content) -> some View {
        content
            .environment(\.tabBarSize, size)
            .safeAreaInset(edge: .bottom, content: RowsView)
            .onReceive(
                NotificationCenter.default
                    .publisher(for: .tabBarVisibilityChanged)
                    .compactMap { $0.object as? Bool }
            ) { visible in
                withAnimation {
                    self.visible = visible
                }
            }
    }
    
    @ViewBuilder
    private func RowsView() -> some View {
        if visible {
            HStack {
                let prefix = allCases.prefix(5)
                
                ForEach(prefix) { tab in
                    Button {
                        selection = tab
                    } label: {
                        tab.label
                            .labelStyle(.bar)
                            .foregroundStyle(selection == tab ? Color.accent : Color(uiColor: #colorLiteral(red: 0.6642268896, green: 0.6642268896, blue: 0.6642268896, alpha: 1)))
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                    .modify { view in
                        if allCases.count > 5 && tab == prefix.last {
                            view
                                .contextMenu {
                                    ForEach(allCases.dropFirst(5)) { contextTab in
                                        Button {
                                            selection = contextTab
                                            pinned = contextTab
                                        } label: {
                                            contextTab.label
                                        }
                                    }
                                }
                        }
                    }
                    .background {
                        if tab == prefix.last {
                            Color.clear
                                .popoverTip(PinedTabTip())
                        }
                    }
                }
            }
            .size { size in
                self.size = size
            }
            .padding(.top, 7)
            .padding(.horizontal, 15)
            .padding(.bottom, 35)
            .background(.bar)
            .overlay(alignment: .top) {
                Divider()
            }
            .transition(.move(edge: .bottom))
        }
    }
}

@available(iOS 18.0, *)
#Preview {
    @Previewable @State var selection: AppViewModel.AppScreen = .cart
    @Previewable @State var pined: AppViewModel.AppScreen = .settings
    
    Text("Hello, world!")
        .configureTips()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .modifier(TabBarModifier(selection: $selection, pinned: $pined))
}
