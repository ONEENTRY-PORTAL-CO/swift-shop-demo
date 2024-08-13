//
//  OrderDatePicker.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/3/24.
//

import SwiftUI

struct OrderDatePicker: View {
    var displayedComponents: DatePicker<Text>.Components
    @Binding var selection: Date
    
    var format: Date.FormatStyle {
        return switch displayedComponents {
            case .date:
                    .dateTime.day().month()
            case .hourAndMinute:
                    .dateTime.hour().minute()
            default:
                    .dateTime
        }
    }
    
    var body: some View {
        Text(selection.formatted(format))
            .overlay {
                DatePicker(
                    "",
                    selection: $selection,
                    displayedComponents: displayedComponents
                )
                .labelsHidden()
                .colorMultiply(.clear)
            }
    }
}

#Preview {
    OrderDatePicker(displayedComponents: .date, selection: .constant(.now))
    OrderDatePicker(displayedComponents: .hourAndMinute, selection: .constant(.now))
}
