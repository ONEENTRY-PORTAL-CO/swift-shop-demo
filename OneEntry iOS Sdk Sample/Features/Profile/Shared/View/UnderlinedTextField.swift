//
//  UnderlinedTextField.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 20.07.2024.
//

import SwiftUI

struct UnderlinedTextField: View {
    var title: LocalizedStringKey
    @Binding var text: String
    
    @State private var height: CGFloat = .zero
    @State private var unlock = false
    
    @State var popover = false
    
    @FocusState private var focused: Bool
    @Namespace private var namespace
    
    private var promt = ""
    private var secured = false
    private var failure: Bool = false
    private var failureAccent: AnyShapeStyle = .init(.red)
    private var tip: UnderlinedTextFieldTip = .init(title: "")
    
    init(_ title: LocalizedStringKey, text: Binding<String>) {
        self.title = title
        self._text = text
    }
    
    var placeholderActive: Bool {
        focused || !text.isEmpty
    }
    
    var body: some View {
        VStack {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(failure ? failureAccent : .init(.gray))
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack {
                FieldView()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .matchedGeometryEffect(id: "field", in: namespace)
                    .focused($focused)
                
                if secured {
                    Button {
                        withAnimation {
                            unlock.toggle()
                        }
                    } label: {
                        Image(systemName: unlock ? "eye" : "eye.slash")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 18, height: 18)
                    }
                    .tint(.primary)
                    .contentTransition(.symbolEffect(.replace))
                }
                
                if failure {
                    Button {
                        popover = true
                    } label: {
                        Image(systemName: "exclamationmark.triangle.fill")
                    }
                    .tint(failureAccent)
                    .popover(isPresented: $popover) { tip }
                }
            }
        }
        .padding(.bottom, 8)
        .background(alignment: .bottom) {
            Capsule()
                .fill(failure ? failureAccent : AnyShapeStyle(Color.primary.opacity(0.2)))
                .frame(height: 1.5)
                .overlay {
                    if !failure {
                        GeometryReader {
                            let width = $0.size.width
                            
                            Capsule()
                                .fill(.primary)
                                .frame(width: focused ? width : 0)
                                .animation(.easeInOut, value: focused)
                        }
                    }
                }
        }
        .animation(.snappy, value: placeholderActive)
    }
    
    @ViewBuilder
    private func FieldView() -> some View {
        if secured && !unlock {
            SecureField(promt, text: $text)
        } else {
            TextField(promt, text: $text)
        }
    }
}

extension UnderlinedTextField {
    func secure(_ secure: Bool = true) -> Self {
        var view = self
        view.secured = secure
        
        return view
    }
    
    func placeholder(_ placeholder: String) -> Self {
        var view = self
        view.promt = placeholder
        
        return view
    }
    
    func failure<S: ShapeStyle>(
        _ condition: Bool = true,
        title: LocalizedStringKey,
        description: LocalizedStringKey? = nil,
        image: Image? = nil,
        accent: S = Color.red
    ) -> Self {
        var view = self
        view.failure = condition
        view.failureAccent = .init(accent)
        view.tip = .init(
            title: title,
            description: description,
            image: image
        )
        
        return view
    }
}

#Preview {
    @Previewable @State var text = ""
    
    Group {
        UnderlinedTextField("Your email", text: $text)
            .placeholder("oneentry@sample.com")
        
        UnderlinedTextField("Your password", text: .constant("password"))
            .secure()
        
        UnderlinedTextField("Confirmation", text: .constant("pass"))
            .secure()
            .failure(title: "Passwords don't match", description: "Please re-enter your password.")
        
        UnderlinedTextField("Name", text: .constant("Archibbald"))
            .failure(title: "Warning", description: "Name has been lock", accent: .orange)
    }
    .padding()
}
