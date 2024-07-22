//
//  ContentView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 28.02.2024.
//

import SwiftUI
import HMToasts

struct ContentView: View {
    @StateObject var fetchingModel = FetchingViewModel()
    
    var body: some View {
//        switch fetchingModel.status {
//            case .success:
//                AppNavigationView()
//                    .environmentObject(fetchingModel)
//                    .initializeToasts()
//                
//            case .failure(let error):
//                FailureView(error: error)
//                
//            case .loading:
//                LoadingView()
//                    .task { await fetchingModel.fetch() }
//        }
        
        NavigationStack {
            VerificationView()
                .environmentObject(RegistrationViewModel())
        }
    }
}

#Preview {
    ContentView()
}
