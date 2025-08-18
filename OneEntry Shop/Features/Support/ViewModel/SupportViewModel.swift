//
//  SupportViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 9/4/24.
//

import Foundation
import SwiftUI
import os.log
import HMToasts

@preconcurrency import OneEntryShared
import OneEntryAttribute
import OneEntryForm
import OneEntryCore

@MainActor
class SupportViewModel: ObservableObject {
    @Published var email: String
    @Published var name: String
    @Published var surname: String
    @Published var topic: ListRow?
    @Published var body: String
    
    @Published var recaptcha: ReCaptcha?
    
    @Published var topics: [ListRow]? = nil
    
    @Published var isValid = false
    @Published var loading = false
    @Published var success = false
    
    @Published var emailError: String?
    @Published var nameError: String?
    @Published var surnameError: String?
    @Published var titleError: String?
    @Published var bodyError: String?
    
    var formMarker: String { "contact_us" }
    var langCode: String { Locale.selected.identifier }
    let logger = Logger(subsystem: "OneEntry Shop", category: "support")
    
    private var validators: [Published<String?>.Publisher] {
        [
            $emailError,
            $nameError,
            $surnameError,
            $titleError,
            $bodyError
        ]
    }
    
    init(
        email: String = "",
        name: String = "",
        surname: String = "",
        body: String = ""
    ) {
        self.email = email
        self.name = name
        self.surname = surname
        self.body = body
        
        validators
            .combine()
            .map { array in
                array.allSatisfy { $0 == nil }
            }
            .assign(to: &$isValid)
        
        $email
            .emailValidatorPublisher
            .map(\.?.rawValue)
            .assign(to: &$emailError)
        
        $name
            .nameValidatorPublisher
            .map(\.?.rawValue)
            .assign(to: &$nameError)
        
        $surname
            .surnameValidatorPublisher
            .map(\.?.rawValue)
            .assign(to: &$surnameError)
        
        $topic
            .map { topic in
                guard topic != nil else { return "Topic is required" }
                
                return nil
            }
            .assign(to: &$titleError)
        
        $body
            .textValidatorPublisher
            .map(\.?.rawValue)
            .assign(to: &$bodyError)
    }
    
    convenience init(
        with user: User,
        title: String = "",
        body: String = ""
    ) {
        self.init(
            email: user.email,
            name: user.name,
            body: body
        )
    }
    
    func submit(
        token: String,
        @DSLBuilder<FormData> additional: @MainActor () -> [FormData] = { [] }
    ) async {
        let feedback = UINotificationFeedbackGenerator()
                        
        do {
            try await FormsService.shared.sendData(
                formIdentifier: formMarker
            ) {
                Locale(langCode) {
                    if let topic {
                        FormData(marker: "topic", attribute: AttributeValue(row: topic.value))
                    }
                    
                    FormData(
                        marker: "text",
                        attribute: AttributeValue(
                            texts: [Text(
                                htmlValue: body,
                                plainValue: body,
                                isEditorDisabled: false
                            )]
                        )
                    )
                    
                    FormData(marker: "email", attribute: AttributeValue(string: email))
                    FormData(marker: "first_nme", attribute: AttributeValue(string: name))
                    FormData(marker: "surname", attribute: AttributeValue(string: surname))
                    
                    for data in additional() {
                        data
                    }
                }
            }
            
            feedback.notificationOccurred(.success)
            
            withAnimation {
                success = true
            }
            
        } catch {
            logger.error("\(error.localizedDescription)")
            
            Toast.shared.present(
                title: "Failure to submit support",
                symbol: "person.badge.shield.exclamationmark",
                tint: .red
            )
            
            feedback.notificationOccurred(.error)
        }
        
        recaptcha = nil
        loading = false
    }
    
    func reset() {
        self.body = ""
        self.isValid = false
        self.emailError = nil
        self.nameError = nil
        self.surnameError = nil
        self.titleError = nil
        self.bodyError = nil
        self.success = false
    }
    
    func fetchTopics() async {
        do {
            let attributes = try await AttributesSetsService.shared.attribute(
                setMarker: "contact_us",
                attributeMarker: "topic",
                langCode: langCode
            )
            
            guard case .list(let list) = attributes else { throw NSError(domain: "The attribute is not a list", code: 500) }
            
            self.topics = list.listTitles
            self.topic = list.listTitles.first
        } catch {
            logger.error("\(error.localizedDescription)")
            
            Toast.shared.present(
                title: "Failed to fetch topics",
                symbol: "shield.lefthalf.filled.trianglebadge.exclamationmark",
                tint: .red
            )
        }
    }
    
    func captchaExecute() async {
        loading = true
        
        do {
            let form = try await FormsService.shared.form(marker: "contact_us", langCode: langCode)
            let attribute = form.attributes.first { $0.marker == "spam" }
            
            // Uncomment this line for server side key
//            let key = attribute?.settings.captchaKey
            
            let key: String? = AppConfig.ReCaptcha.key
            let domain = attribute?.settings.captcha?.domainNames.first
            
            guard let key, let domain, let url = URL(string: "https://" + domain) else { throw CaptchaError.captchaKeyOrDomainNotFound }
            
            recaptcha = .init(key: key, domain: url)
            
        } catch {
            logger.error("\(error.localizedDescription)")
            
            Toast.shared.present(
                title: "Error",
                symbol: error.localizedDescription,
                tint: .red
            )
        }
    }
}

extension SupportViewModel {
    enum CaptchaError: String, LocalizedError {
        case captchaKeyOrDomainNotFound = "Captcha key or domain not found"
        
        var errorDescription: String? { rawValue }
    }
}
