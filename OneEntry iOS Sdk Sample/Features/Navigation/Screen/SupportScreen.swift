//
//  SupportScreen.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 11/8/24.
//

import SwiftUI

struct SupportScreen: View {
    @EnvironmentObject var authModel: AuthViewModel
    
    var body: some View {
        NavigationStack {
            Group {
                switch authModel.user {
                    case .authenticated(let user):
                        SupportView(supportModel: .init(with: user))
                    default:
                        SupportView(supportModel: .init())
                }
            }
            .tabBarVisible(false)
            .navigationContent(title: "Support")
        }
    }
}

#Preview {
    SupportScreen()
}
