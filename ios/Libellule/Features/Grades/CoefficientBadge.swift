//
//  CoefficientBadge.swift
//  Libellule
//
//  Created by Jules Jung on 30/12/2026.
//

import SwiftUI

struct CoefficientBadge: View {
    let coefficient: Decimal
    let tint = Color(.accent)
    
    private var fill: Decimal {
        min(0.5, 0.10 + 0.16 * max(0, coefficient - 0.5))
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
        .background(tint.opacity((fill as NSDecimalNumber).doubleValue), in: Capsule())
    }
}

#Preview {
    CoefficientBadge(coefficient: 0.25)
    CoefficientBadge(coefficient: 0.5)
    CoefficientBadge(coefficient: 0.75)
    CoefficientBadge(coefficient: 1)
    CoefficientBadge(coefficient: 1.5)
    CoefficientBadge(coefficient: 2)
    CoefficientBadge(coefficient: 2.5)
    CoefficientBadge(coefficient: 3)
}
