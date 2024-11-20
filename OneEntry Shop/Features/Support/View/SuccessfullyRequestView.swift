//
//  SuccessfullyRequestView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 11/1/24.
//

import SwiftUI
import Lottie

struct SuccessfullyRequestView: View {
    var action: (() -> Void)? = nil
    
    var body: some View {
        VStack {
            LottieView(animation: .named("successfully"))
                .resizable()
                .looping()
                .scaledToFit()
            
            Text("Your request has been sent successfully ✅")
                .font(.headline)
            
            if let action {
                Button("Create a new appeal", action: action)
            }
        }
    }
}

#Preview {
    SuccessfullyRequestView()
}
