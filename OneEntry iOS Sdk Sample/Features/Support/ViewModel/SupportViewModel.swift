//
//  SupportViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 9/4/24.
//

import Foundation
import SwiftUI
import SwiftyBeaver
import HMToasts
import OneEntry

extension OneEntryList: @retroactive Hashable {
    public static func == (lhs: OneEntry.OneEntryList, rhs: OneEntry.OneEntryList) -> Bool {
        lhs.title == rhs.title && lhs.value == rhs.value
    }
    
    public func hash(into hasher: inout Hasher) {
        hasher.combine(title)
        hasher.combine(value)
    }
}

@MainActor
class SupportViewModel: ObservableObject {
    @Published var email: String
    @Published var name: String
    @Published var surname: String
    @Published var topic: OneEntryList?
    @Published var body: String
    
    @Published var recaptcha: ReCaptcha?
    
    @Published var topics: [OneEntryList]? = nil
    
    @Published var isValid = false
    @Published var loading = false
    
    @Published var emailError: String?
    @Published var nameError: String?
    @Published var surnameError: String?
    @Published var titleError: String?
    @Published var bodyError: String?
    
    var formMarker: String { "contact_us" }
    var langCode: String { Locale.selected.identifier }
    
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
            .dropFirst()
            .assign(to: &$isValid)
        
        $email
            .emailValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: &$emailError)
        
        $name
            .nameValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: &$nameError)
        
        $surname
            .surnameValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: &$surnameError)
        
        $topic
            .map { topic in
                guard topic != nil else { return "Topic is required" }
                
                return nil
            }
            .dropFirst()
            .assign(to: &$titleError)
        
        $body
            .textValidatorPublisher
            .dropFirst()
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
        @ResultBuilder<FormData> additional: @MainActor () -> [FormData] = { [] }
    ) async {
        let feedback = UINotificationFeedbackGenerator()
        
        do {                        
            try await FormsService.shared.sendData(
                with: formMarker,
                locale: langCode
            ) {
                if let topic {
                    FormData(type: \.list, marker: "topic", value: [topic])
                }
                
                FormData(type: \.text, marker: "text", value: [.init(html: body, plain: body)])
                FormData(type: \.string, marker: "email", value: email)
                FormData(type: \.string, marker: "first_nme", value: name)
                FormData(type: \.string, marker: "surname", value: surname)
                
                for data in additional() {
                    data
                }
            }
            
            reset()
            
            Toast.shared.present(
                title: "Successfully submitted order support",
                symbol: "person.badge.shield.checkmark",
                tint: .green
            )
            
            feedback.notificationOccurred(.success)
        } catch {
            recaptcha = nil
            
            SwiftyBeaver.error(error)
            
            Toast.shared.present(
                title: "Failure to submit support",
                symbol: "person.badge.shield.exclamationmark",
                tint: .red
            )
            
            feedback.notificationOccurred(.error)
        }
        
        loading = false
    }
    
    func reset() {
        self.topic = nil
        self.body = ""
    }
    
    func fetchTopics() async {
        do {
            let attributes = try await AttributesService.shared.attribute(
                with: "topic",
                from: "contact_us",
                langCode: langCode
            )
            
            self.topics = attributes.listTitles
            self.topic = attributes.listTitles.first
        } catch {
            SwiftyBeaver.error(error)
            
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
            let form = try await FormsService.shared.form(with: "contact_us", langCode: langCode)
            let attribute = form.attributes.first { $0.marker == "spam" }
            let key = attribute?.settings.captchaKey
            let domain = attribute?.settings.captchaKeyDomain
            
            guard let key, let domain, let url = URL(string: domain) else { throw CaptchaError.captchaKeyOrDomainNotFound }
            
            recaptcha = .init(key: key, domain: url)
            
        } catch {
            SwiftyBeaver.error(error)
            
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
