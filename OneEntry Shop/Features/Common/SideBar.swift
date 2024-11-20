//
//  SideBar.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 14.03.2024.
//

import SwiftUI

struct SideBar: View {
    @State private var selection: AppLocale?
    
    @EnvironmentObject var appModel: AppViewModel
    
    @Environment(\.locales) var locales
    @Environment(\.locale) var locale
    
    var body: some View {
        VStack(alignment: .leading, spacing: 25) {
            Image("logo.large")
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 100, alignment: .top)
            
            ForEach(AppViewModel.AppScreen.allCases) { tab in
                SideBarItem(tab) {
                    appModel.screen = tab
                    appModel.sideBarActive = false
                }
            }                      
            
            Menu {
                ForEach(locales) { locale in
                    Button(locale.name) {
                        selection = locale
                    }
                }
            } label: {
                let locale = locales.first {
                    $0.code == self.locale.identifier
                }
                
                if let locale {
                    HStack(spacing: 15) {
                        Image(systemName: "translate")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 25, height: 25, alignment: .leading)
                        
                        Text(verbatim: "\(locale.name) \(locale.image ?? "")")
                    }
                    .tint(.primary)
                }
            }
            
            Spacer()
        }
        .padding()
        .frame(maxWidth: 250, maxHeight: .infinity)
        .alert(
            "Are you sure you want to change the localization?",
            isPresented: .init(
                get: { selection != nil },
                set: { _ in selection = nil }
            )
        ) {
            Button("I want to change it! 🤟", role: .destructive) {
                if let selection {
                    Locale.change(.init(identifier: selection.code))
                }
            }
            
            Button("I'd better think about it 🤔", role: .cancel) { }
        } message: {
            Text("It may take some time.")
        }
    }
    
    @ViewBuilder
    private func SideBarItem(_ tab: some TabItem, action: @escaping () -> Void) -> some View {
        Button {
            action()
        } label: {
            TabBarLabel(tab: tab)
                .labelStyle(.side)
        }
        .tint(.primary)
    }
}

#Preview("Side bar", traits: .sizeThatFitsLayout) {
    SideBar()
        .environmentObject(AppViewModel())
}
