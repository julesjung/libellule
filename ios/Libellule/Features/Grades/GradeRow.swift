//
//  GradeRow.swift
//  Libellule
//
//  Created by Jules Jung on 30/12/2026.
//

import SwiftUI
import LibelluleKit

struct GradeRow: View {
    let assignment: Assignment
    let isExpanded: Bool
    let onTap: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button(action: onTap) { summary }.buttonStyle(.plain)
            
            if isExpanded {
                ClassRangeView(assignment: assignment)
            }
        }
    }
    
    private var summary: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 1) {
                Text(assignment.label.isEmpty ? FFIDate.date.date(from: assignment.date)!.formatted(.dateTime.weekday(.wide).day().month(.wide)) : assignment.label)
            }
            Spacer()
            CoefficientBadge(coefficient: Decimal(string: String(assignment.coefficient))!)
            VStack(alignment: .trailing, spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: 0) {
                    switch assignment.grade {
                    case .graded(let grade):
                        Text(grade)
                            .font(.title3.weight(.semibold))
                        Text("/\(assignment.scale)")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    case .absent:
                        Text("Abs.")
                    case .exempted:
                        Text("Dispensé")
                    case .notGraded:
                        Text("Non Noté")
                    case .unfit:
                        Text("Inapte")
                    case .notSubmitted:
                        Text("Non Rendu")
                    case .absentZero:
                        Text("Abs.")
                    case .notSubmittedZero:
                        Text("Non Rendu")
                    }
                    
                }
            }
            .monospacedDigit()
        }
        .contentShape(Rectangle())
    }
}
