//
//  OrderSupportView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/30/24.
//

import SwiftUI
import OneEntry
import HMToasts

struct SupportView: View {
    @StateObject var supportModel: SupportViewModel
    
    @FocusState var focus: FieldFocus?
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        if !supportModel.success {
            ZStack {
                if let topics = supportModel.topics {
                    FormView(topics)
                } else {
                    ProgressView()
                        .task(supportModel.fetchTopics)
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
            .overlay(alignment: .bottom) {
                if let recaptcha = supportModel.recaptcha {
                    ReCaptchaViewControllerRepresentable(recaptcha: recaptcha) { [weak supportModel] token in
                        Task {
                            await supportModel?.submit(token: token)
                            dismiss()
                        }
                    }
                }
            }
        } else {
            SuccessfullyRequestView {
                supportModel.reset()
            }
        }
    }
    
    @ViewBuilder
    func FormView(_ topics: [OneEntryList]) -> some View {
        Form {
            FormSection(
                title: "E-Mail",
                error: supportModel.emailError?.localized
            ) {
                TextField("oneentry@sample.com", text: $supportModel.email)
                    .textContentType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .submitLabel(.continue)
                    .focused($focus, equals: .email)
            }
            
            FormSection(
                title: "First name",
                error: supportModel.nameError?.localized
            ) {
                TextField("One", text: $supportModel.name)
                    .textContentType(.name)
                    .submitLabel(.continue)
                    .focused($focus, equals: .name)
            }
            
            FormSection(
                title: "Second name",
                error: supportModel.surnameError?.localized
            ) {
                TextField("Entry", text: $supportModel.surname)
                    .textContentType(.familyName)
                    .submitLabel(.continue)
                    .focused($focus, equals: .surname)
            }
            
            FormSection(
                title: "Topic",
                error: supportModel.titleError?.localized
            ) {
                Picker("Choose a topic", selection: $supportModel.topic) {
                    ForEach(topics, id: \.title) { topic in
                        Text(topic.title)
                            .tag(topic as OneEntryList?)
                    }
                }
            }
            
            FormSection(
                title: "Text",
                error: supportModel.bodyError?.localized
            ) {
                TextEditor(text: $supportModel.body)
                    .focused($focus, equals: .body)
                    .frame(minHeight: 100)
            }
            
            Section {
                AuthButton(title: "Submit", action: submit)
                    .weight(.bold)
                    .loadable(supportModel.loading)
                    .disabled(!supportModel.isValid)
                    .opacity(supportModel.isValid ? 1 : 0.5)
                    .animation(.default, value: supportModel.isValid)
                    .animation(.default, value: supportModel.loading)
                    .tint(Color.white)
                    .listRowBackground(Color.clear)
                    .frame(maxWidth: .infinity)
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
                    .foregroundStyle(.orange)
            }
        }
    }
}

extension SupportView {
    func submit() {
        Task(operation: supportModel.captchaExecute)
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
        SupportView(supportModel: OrderSupportViewModel(.paid, user: .preview))
    }
}
#endif
