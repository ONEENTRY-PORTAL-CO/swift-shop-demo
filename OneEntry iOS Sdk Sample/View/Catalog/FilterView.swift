//
//  FilterView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 12.03.2024.
//

import SwiftUI
import FetchingResult

struct FilterView: View {
    @EnvironmentObject var filterModel: FilterViewModel
    
    @Environment(\.dismiss) var dismiss
    
    var status: FetchingStatus {
        filterModel.products.status
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 25) {
                Section {
                    PriceView()
                } header: {
                    HStack {
                        Text("Price")
                        
                        Spacer()
                        
                        Button("Reset") {
                            filterModel.reset()
                        }
                    }
                    .font(.headline)
                }
                Section {
                    ColorView()
                } header: {
                    Text("Color")
                        .font(.headline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding()
        }
        .safeAreaInset(edge: .bottom) {
            let condition = status == .loading
            
            Group {
                if condition {
                    ProgressView()
                } else {
                    Button("APPLY") {
                        Task {
                            await filterModel.apply {
                                dismiss()
                            }
                        }
                    }
                    .font(.title2)
                    .fontWeight(.bold)
                }
            }
            .tint(.white)
            .frame(maxWidth: condition ? nil : .infinity)
            .padding()
            .background(.accent)
            .clipShape(Capsule())
            .padding()
            .animation(.default, value: status)
        }
        .interactiveDismissDisabled(status == .loading)
    }
    
    @ViewBuilder
    func PriceView() -> some View {
        HStack(spacing: 45) {
            CapsuledTextField(placeholder: "From", value: $filterModel.from, formatter: filterModel.formatter)
            
            CapsuledTextField(placeholder: "To", value: $filterModel.to, formatter: filterModel.formatter)
        }
        
        Slider(
            value: $filterModel.to,
            in: filterModel.minPrice...filterModel.maxPrice,
            step: 1
        ) {
            Text("")
        } minimumValueLabel: {
            Text("\(filterModel.minPrice, specifier: "%.0f")")
        } maximumValueLabel: {
            Text("\(filterModel.maxPrice, specifier: "%.0f")")
        }
    }
    
    @ViewBuilder
    func ColorView() -> some View {
        let columns: [GridItem] = .init(
            repeating: .init(.flexible()),
            count: 4
        )
        
        LazyVGrid(columns: columns, alignment: .leading) {
            ForEach(ProductColor.allCases) { color in
                let condition = filterModel.selectedColor == color
                
                HStack {
                    color.color
                        .frame(width: 30, height: 30)
                        .clipShape(Circle())
                        .overlay {
                            Circle()
                                .stroke(condition ? .accent : .clear, lineWidth: 3)
                        }
                    
                    Text(color.description)
                        .font(.caption)
                        .foregroundStyle(condition ? .accent : .gray)
                }
                .onTapGesture {
                    withAnimation {
                        filterModel.selectedColor = color
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    func CapsuledTextField<V>(placeholder: String, value: Binding<V>, formatter: Formatter) -> some View {
        HStack {
            Text(placeholder)
                .font(.callout)
                .foregroundStyle(.gray)
            
            TextField("", value: value, formatter: formatter)
        }
        .padding(7)
        .background(.regularMaterial)
        .clipShape(Capsule())
    }
}

#Preview {
    FilterView()
        .environmentObject(FilterViewModel(min: 0, max: 50))
}
