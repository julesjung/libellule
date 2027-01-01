//
//  CoefficientBadge.swift
//  Libellule
//
//  Created by Jules Jung on 30/12/2026.
//

import SwiftUI

struct CoefficientBadge: View {
    @Environment(\.colorScheme) private var colorScheme

    let coefficient: Decimal
    let tint: Color
    
    private var fill: Color {
        let strength = min(max((NSDecimalNumber(decimal: coefficient).doubleValue - 0.25) / 3, 0), 1)
        var hue: CGFloat = 0, saturation: CGFloat = 0
        UIColor(tint).getHue(&hue, saturation: &saturation, brightness: nil, alpha: nil)

        return colorScheme == .dark
            ? Color(hue: hue, saturation: min(saturation, 0.5), brightness: 0.28 + 0.17 * strength)
            : Color(hue: hue, saturation: min(saturation, 0.12 + 0.28 * strength), brightness: 0.95 - 0.1 * strength)
    }
    
    var body: some View {
        HStack(alignment: .lastTextBaseline, spacing: 2) {
            Image(systemName: "multiply")
            Text(coefficient, format: .number.precision(.fractionLength(0...2)))
        }
        .font(.footnote.weight(.semibold))
        .monospacedDigit()
        .padding(.horizontal, 8)
        .frame(minWidth: 36, minHeight: 24)
        .background(fill, in: Capsule())
    }
}
