//
//  SideBar.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 14.03.2024.
//

import SwiftUI

struct SideBar: View {
    @State private var localeCode: String?
    
    @EnvironmentObject var appModel: AppViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 25) {
            Image("logo.large")
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 200, alignment: .top)
            
            SideBarItem("My Profile", image: Image(systemName: "person.circle")) {
                appModel.screen = .settings
                appModel.sideBarActive = false
            }
            
            SideBarItem("My Orders", image: Image(systemName: "list.bullet.rectangle")) {
                appModel.screen = .orders
                appModel.sideBarActive = false
            }
            
            SideBarItem("Favorites", image: Image(systemName: "heart")) {
                appModel.screen = .favorites
                appModel.sideBarActive = false
            }
            
            SideBarItem("Contacts", image: Image(systemName: "phone.bubble.left")) {
                appModel.screen = .support
                appModel.sideBarActive = false
            }
            
            Menu {
                ForEach(Bundle.main.localizations, id: \.self) { id in
                    Button(id) {
                        localeCode = id
                    }
                }
            } label: {
                HStack(spacing: 15) {
                    Image(systemName: "translate")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 25, height: 25, alignment: .leading)
                    
                    Text(appModel.locale.identifier)
                }
                .tint(.primary)
            }
            
            Spacer()
        }
        .padding()
        .frame(maxWidth: 250, maxHeight: .infinity)
        .alert(
            "Are you sure you want to change the localization?",
            isPresented: .init(
                get: { localeCode != nil },
                set: { _ in localeCode = nil }
            )
        ) {
            Button("I want to change it! 🤟", role: .destructive) {
                if let localeCode {
                    Locale.change(.init(identifier: localeCode))
                }
            }
            
            Button("I'd better think about it 🤔", role: .cancel) { }
        } message: {
            Text("It may take some time.")
        }
    }
    
    @ViewBuilder
    private func SideBarItem(_ title: String, image: Image, action: @escaping () -> Void) -> some View {
        Button {
            action()
        } label: {
            HStack(spacing: 15) {
                image
                    .resizable()
                    .scaledToFit()
                    .frame(width: 25, height: 25, alignment: .leading)
                
                Text(title)
            }
        }
        .tint(.primary)
    }
}

#Preview("Side bar", traits: .sizeThatFitsLayout) {
    SideBar()
        .environmentObject(AppViewModel())
}
