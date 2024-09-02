//
//  PinedTabTip.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 9/2/24.
//

import Foundation
import TipKit

struct PinedTabTip: Tip {
    var title: Text {
        Text("Pinned tabs")
    }
    
    var message: Text? {
        Text("The context menu is triggered by a long press, you can select the tab you are interested in, thereby fixing it in place of the previous one")
    }
    
    var image: Image? {
        Image(systemName: "pin")
    }
}
