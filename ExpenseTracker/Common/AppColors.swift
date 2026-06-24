//
//  AppColors.swift
//  ExpenseTracker
//
//  Created by Rawan Elsayed on 09/06/2026.
//

import Foundation
import UIKit

struct AppColors {
    // Backgrounds
    static let background = UIColor(hex: "#1C1C1E")
    static let cardBackground = UIColor(hex: "#2C2C2E")
    static let cellBackground = UIColor(hex: "#3A3A3C")
    
    // Accents
    static let primary = UIColor(hex: "#6C63FF")
    static let success = UIColor(hex: "#30D158")
    static let warning = UIColor(hex: "#FFD60A")
    static let danger = UIColor(hex: "#FF453A")
    
    // Text
    static let primaryText = UIColor(hex: "#FFFFFF")
    static let secondaryText = UIColor(hex: "#8E8E93")
}

// Helper to use hex colors easily
extension UIColor {
    convenience init(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        var rgb: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&rgb)
        let r = CGFloat((rgb & 0xFF0000) >> 16) / 255.0
        let g = CGFloat((rgb & 0x00FF00) >> 8) / 255.0
        let b = CGFloat(rgb & 0x0000FF) / 255.0
        self.init(red: r, green: g, blue: b, alpha: 1.0)
    }
}
