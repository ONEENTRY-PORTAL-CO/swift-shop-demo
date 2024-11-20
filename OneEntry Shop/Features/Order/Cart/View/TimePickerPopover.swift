//
//  TimePickerPopover.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 10/29/24.
//

import SwiftUI
import Shimmer

struct TimePickerPopover: View {
    @ObservedObject var timeModel = DeliveryTimeViewModel()
    
    var columns: [GridItem] = .init(repeating: .init(.flexible(minimum: 70)), count: 4)
    var _onSelect: (Delivery.Time) -> Void = { _ in }
    
    var body: some View {
        LazyVGrid(columns: columns) {
            if let times = timeModel.times {
                Rows(times)
            } else {
                Placeholders()
            }
        }
        .animation(.default, value: timeModel.times)
        .task(timeModel.fetch)
    }
    
    @ViewBuilder
    func Rows(_ times: [Delivery.Time]) -> some View {
        ForEach(times) { time in
            Button {
                _onSelect(time)
            } label: {
                Text(time.name)
                    .font(.footnote)
                    .fontWeight(.medium)
                    .frame(width: 70, height: 35)
                    .background {
                        Capsule()
                            .stroke()
                    }
                    .foregroundStyle(time.status == .available ? .accent : .gray)
            }
            .buttonStyle(.plain)
            .disabled(time.status == .unavailable)
        }
    }
    
    @ViewBuilder
    func Placeholders() -> some View {
        ForEach(0..<12) { _ in
            Capsule()
                .fill(Color(.systemGray5))
                .frame(width: 70, height: 35)
                .shimmering()
        }
    }
}

extension TimePickerPopover {
    func onSelect(perform: @escaping (Delivery.Time) -> Void) -> Self {
        var view = self
        view._onSelect = perform
        
        return view
    }
}

#Preview {
    TimePickerPopover()
        .padding()
}
