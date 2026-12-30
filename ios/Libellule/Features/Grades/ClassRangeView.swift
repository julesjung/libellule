//
//  ClassRangeView.swift
//  Libellule
//
//  Created by Jules Jung on 30/12/2026.
//

import SwiftUI
import LibelluleKit

struct ClassRangeView: View {
    let assignment: Assignment
    let tint = Color.accent
    
    var scale: Double {
        try! Double(assignment.scale, format: .number.locale(Locale(identifier: "fr_FR")))
    }
    var maxGrade: Double {
        try! Double(assignment.maxGrade, format: .number.locale(Locale(identifier: "fr_FR")))
    }
    var minGrade: Double {
        try! Double(assignment.minGrade, format: .number.locale(Locale(identifier: "fr_FR")))
    }
    var average: Double {
        try! Double(assignment.average, format: .number.locale(Locale(identifier: "fr_FR")))
    }
    var grade: Double? {
        if case .graded(let grade) = assignment.grade {
            return try? Double(grade, format: .number.locale(Locale(identifier: "fr_FR")))
        }
        return nil
    }
    
    var body: some View {
        VStack(spacing: 8) {
            GeometryReader { geometry in
                let x = { (value: Double) -> CGFloat in
                    geometry.size.width * min(max(value / scale, 0), 1)
                }
                
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color(.separator))
                        .frame(height: 6)
                    Capsule()
                        .fill(tint.opacity(0.4))
                        .frame(width: x(maxGrade) - x(minGrade), height: 6)
                        .offset(x: x(minGrade))
                    Capsule()
                        .fill(Color.primary)
                        .frame(width: 3, height: 18)
                        .offset(x: x(average) - 1.5)
                    if let grade {
                        Circle()
                            .fill(tint)
                            .overlay(Circle().strokeBorder(Color(.secondarySystemGroupedBackground), lineWidth: 2))
                            .frame(width: 16, height: 16)
                            .offset(x: x(grade) - 8)
                    }
                }
                .frame(maxHeight: .infinity)
            }
            .frame(height: 20)
            
            HStack {
                Text("Min. \(assignment.minGrade)")
                Spacer()
                Text("Moy. \(assignment.average)")
                Spacer()
                Text("Max. \(assignment.maxGrade)")
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
            .monospacedDigit()
        }
    }
}
