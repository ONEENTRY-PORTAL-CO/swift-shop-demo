//
//  FilterView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 12.03.2024.
//

import SwiftUI
import FetchingResult
import Sliders

struct FilterView: View {
    var from: Double
    var to: Double
    var colors: [ProductColor]
    var stickers: [Sticker]
    @Binding var filter: Filter?
    
    @StateObject var filterModel: FilterViewModel
    
    @Environment(\.dismiss) var dismiss
        
    let formatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter
    }()
    
    init(
        from: Double,
        to: Double,
        colors: [ProductColor],
        stickers: [Sticker],
        filter: Binding<Filter?> = .constant(nil)
    ) {
        let filterModel = FilterViewModel(from: from, to: to)
        
        self.from = from
        self.to = to
        self.colors = colors
        self.stickers = stickers
        self._filter = filter
        self._filterModel = .init(wrappedValue: filterModel)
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
                    ColorsGrid()
                } header: {
                    Text("Color")
                        .font(.headline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding()
        }
        .safeAreaInset(edge: .bottom) {
            Button("APPLY") {
                filterModel.apply()
                dismiss()
            }
            .font(.title2)
            .fontWeight(.bold)
            .tint(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(.accent)
            .clipShape(Capsule())
            .padding()
        }
        .onReceive(
            filterModel.$filter
                .dropFirst()
        ) { filter in
            self.filter = filter
        }
    }
    
    @ViewBuilder
    func PriceView() -> some View {
        HStack(spacing: 45) {
            CapsuledTextField(placeholder: "From", value: $filterModel.from, formatter: formatter)
            
            CapsuledTextField(placeholder: "To", value: $filterModel.to, formatter: formatter)
        }
        
        RangeSlider(
            lowValue: $filterModel.from,
            highValue: $filterModel.to,
            in: 0...to,
            step: 1,
            showValues: false,
            color: .accent
        ) { _ in
            
        }        
    }
    
    @ViewBuilder
    func ColorsGrid() -> some View {
        let columns: [GridItem] = .init(
            repeating: .init(.flexible()),
            count: 4
        )
        
        LazyVGrid(columns: columns, alignment: .leading) {
            ForEach(colors) { color in
                let condition = filterModel.color == color
                
                HStack {
                    color.color
                        .frame(width: 30, height: 30)
                        .clipShape(Circle())
                        .overlay {
                            Circle()
                                .stroke(condition ? .accent : .clear, lineWidth: 3)
                        }
                    
                    Text(color.value)
                        .font(.caption)
                        .foregroundStyle(condition ? .accent : .gray)
                }
                .onTapGesture {
                    withAnimation {
                        filterModel.color = condition ? nil : color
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
    FilterView(from: 0, to: 1000, colors: ProductColor.allCases, stickers: [.bestSeller])
}
