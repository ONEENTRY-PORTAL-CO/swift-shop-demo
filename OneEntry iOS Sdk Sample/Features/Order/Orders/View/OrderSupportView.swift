//
//  OrderSupportView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/30/24.
//

import SwiftUI

struct OrderSupportView: View {
    @StateObject var supporModel: OrderSupportViewModel
    
    @FocusState var focus: FieldFocus?
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        Form {
            FormSection(
                title: "E-mail",
                error: supporModel.emailError?.localized
            ) {
                TextField("oneentry@sample.com", text: $supporModel.email)
                    .textContentType(.emailAddress)
                    .submitLabel(.continue)
                    .focused($focus, equals: .email)
            }
            
            FormSection(
                title: "First name",
                error: supporModel.nameError?.localized
            ) {
                TextField("One", text: $supporModel.name)
                    .textContentType(.name)
                    .submitLabel(.continue)
                    .focused($focus, equals: .name)
            }
                
            FormSection(
                title: "Second name",
                error: supporModel.surnameError?.localized
            ) {
                TextField("Entry", text: $supporModel.surname)
                    .textContentType(.familyName)
                    .submitLabel(.continue)
                    .focused($focus, equals: .surname)
            }
            
            FormSection(
                title: "Title",
                error: supporModel.titleError?.localized
            ) {
                TextField("Topic", text: $supporModel.title)
                    .submitLabel(.continue)
                    .focused($focus, equals: .title)
            }
            
            FormSection(
                title: "Text",
                error: supporModel.bodyError?.localized
            ) {
                TextEditor(text: $supporModel.body)
                    .focused($focus, equals: .body)
                    .frame(minHeight: 100)
            }
            
            Section {
                AuthButton(title: "Submit", action: submit)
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
        .onSubmit(of: .text) {
            switch focus {
                case .email:
                    focus = .name
                case .name:
                    focus = .surname
                case .surname:
                    focus = .title
                case .title:
                    focus = .body
                case .body:
                    focus = nil
                case nil:
                    focus = nil
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Button("Done") {
                    focus = nil
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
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

extension OrderSupportView {
    func submit() {
        Task {
            await supporModel.submit()
            
            dismiss()
        }
    }
    
    enum FieldFocus {
        case email
        case name
        case surname
        case title
        case body
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        OrderSupportView(supporModel: .init(.paid, user: .preview))
    }
}
#endif
