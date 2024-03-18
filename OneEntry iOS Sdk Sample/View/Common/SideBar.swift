//
//  SideBar.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 14.03.2024.
//

import SwiftUI

struct SideBar: View {
    @EnvironmentObject var appModel: AppViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 25) {
            Image("logo.large")
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 200, alignment: .top)
            
            SideBarItem("My Profile", image: Image(systemName: "person.circle")) {
                appModel.screen = .settings
            }
            
            SideBarItem("My Orders", image: Image(systemName: "list.bullet.rectangle")) {
                appModel.screen = .orders
            }
            
            SideBarItem("Favorites", image: Image(systemName: "heart")) {
                appModel.screen = .favorites
            }
            
            SideBarItem("Payments", image: Image(systemName: "creditcard")) {

            }
            
            SideBarItem("Contacts", image: Image(systemName: "phone.bubble.left")) {
                
            }
            
            Spacer()
        }
        .padding()
        .frame(maxWidth: 250, maxHeight: .infinity)
        .background(Material.regular)
        .clipShape(.rect(bottomTrailingRadius: 20, topTrailingRadius: 20))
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
