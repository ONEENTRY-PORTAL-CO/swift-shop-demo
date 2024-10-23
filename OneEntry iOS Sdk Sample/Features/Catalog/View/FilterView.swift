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
    var colors: [ProductColor]
    var stickers: [Sticker]
    @Binding var filter: Filter?
    
    @EnvironmentObject var filterModel: FilterViewModel
    
    @Environment(\.dismiss) var dismiss
        
    let formatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter
    }()
    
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
                
                Section {
                    StickersGrid()
                } header: {
                    Text("Sticker")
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
            in: 0...filterModel.max,
            step: 1,
            showValues: false,
            color: .accent
        ) { _ in
            
        }        
    }
    
    @ViewBuilder
    func ColorsGrid() -> some View {
        let columns: [GridItem] = [ .init(.adaptive(minimum: 80)) ]
        
        LazyVGrid(columns: columns, alignment: .leading) {
            ForEach(colors) { color in
                let selected = filterModel.color == color
                
                DetailProduct.ColorsContainerView(colors: [color])
                    .foregroundStyle(selected ? .accent : .gray, selected ? .accent : .clear)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .onTapGesture {
                        withAnimation {
                            filterModel.color = selected ? nil : color
                        }
                    }
            }
        }
    }
    
    @ViewBuilder
    func StickersGrid() -> some View {
        let columns: [GridItem] = [ .init(.adaptive(minimum: 100)) ]
        
        LazyVGrid(columns: columns, alignment: .leading) {
            ForEach(stickers) { sticker in
                let selected = filterModel.sticker == sticker
                
                StickerView(sticker: sticker, selected: selected)
                    .onTapGesture {
                        withAnimation {
                            filterModel.sticker = selected ? nil : sticker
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
    FilterView(colors: ProductColor.allCases, stickers: .init(repeating: .bestSeller, count: 4), filter: .constant(nil))
        .environmentObject(FilterViewModel(from: 0, to: 1000))
}
