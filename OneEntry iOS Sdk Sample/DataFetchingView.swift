//
//  DataFetchingView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 29.07.2024.
//

import SwiftUI

struct DataFetchingView: View {
    @StateObject var userModel: UserViewModel
    @StateObject var fetchingModel = FetchingViewModel()
    
    var body: some View {
        switch fetchingModel.status {
            case .success:
                AppNavigationView()
                    .environmentObject(fetchingModel)
                    .environmentObject(userModel)
                    .environment(\.menuLabels, fetchingModel.menuReceiver.labels.value ?? [:])
                
            case .failure(let error):
                FailureView(error: error)
                
            case .loading:
                LoadingView()
                    .task { await fetchingModel.fetch() }
        }
    }
}

#Preview {
    DataFetchingView(userModel: .init(.preview))
}
