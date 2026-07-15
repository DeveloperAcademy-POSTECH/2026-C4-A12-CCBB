//
//  Color+Hex.swift
//  RunMate
//

import SwiftUI

extension Color {
    init(hex: UInt) {
        // Color #191919
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
