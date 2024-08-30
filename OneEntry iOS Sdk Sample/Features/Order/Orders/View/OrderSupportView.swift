//
//  OrderSupportView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/30/24.
//

import SwiftUI

struct OrderSupportView: View {
    @StateObject var supporModel: OrderSupportViewModel
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        Form {
            FormSection(
                title: "E-mail",
                error: supporModel.emailError?.localized
            ) {
                TextField("oneentry@sample.com", text: $supporModel.email)
            }
            
            FormSection(
                title: "First name",
                error: supporModel.nameError?.localized
            ) {
                TextField("One", text: $supporModel.name)
            }
                
            FormSection(
                title: "Second name",
                error: supporModel.surnameError?.localized
            ) {
                TextField("Entry", text: $supporModel.surname)
            }
            
            FormSection(
                title: "Title",
                error: supporModel.titleError?.localized
            ) {
                TextField("Topic", text: $supporModel.title)
            }
            
            FormSection(
                title: "Text",
                error: supporModel.bodyError?.localized
            ) {
                TextEditor(text: $supporModel.body)
                    .frame(minHeight: 100)
            }
            
            Section {
                AuthButton(title: "Submit") {
                    Task {
                        await supporModel.submit()
                        
                        dismiss()
                    }
                }
                .weight(.bold)
                .loadable(supporModel.loading)
                .disabled(!supporModel.isValid)
                .opacity(supporModel.isValid ? 1 : 0.5)
                .tint(Color.white)
                .listRowBackground(Color.clear)
                .frame(maxWidth: .infinity)
                .animation(.default, value: supporModel.isValid)
                .animation(.default, value: supporModel.loading)
            }
        }
        .navigationTitle("Support")
        .toolbar(.hidden, for: .tabBar)
    }
    
    @ViewBuilder
    func FormSection(
        title: LocalizedStringKey,
        error: LocalizedStringKey?,
        @ViewBuilder content: () -> some View
    ) -> some View {
        Section {
            content()
        } header: {
            Text(title)
        } footer: {
            if let error {
                Text(error)
                    .foregroundStyle(.red)
            }
        }
    }
}

#Preview {
    NavigationStack {
        OrderSupportView(supporModel: .init(.paid, user: .preview))
    }
}
