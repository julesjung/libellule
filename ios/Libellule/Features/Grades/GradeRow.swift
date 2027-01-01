//
//  GradeRow.swift
//  Libellule
//
//  Created by Jules Jung on 30/12/2026.
//

import SwiftUI
import LibelluleKit

struct GradeRow: View {
    let grade: Grade
    let impact: Decimal?
    let tint: Color
    let isExpanded: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) { summary }
            .buttonStyle(.plain)
            .listRowSeparator(isExpanded ? .hidden : .automatic, edges: .bottom)
        
        if isExpanded {
            ClassRangeView(metrics: ClassRangeMetrics(grade: grade), tint: tint)
                .listRowInsets(.top, 0)
                .listRowSeparator(.hidden, edges: .top)
        }
    }
    
    private var summary: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(grade.title.isEmpty ? FFIDate.date.date(from: grade.date)!.formatted(.dateTime.weekday(.wide).day().month(.wide)) : grade.title)
                if let impact, impact.magnitude >= 0.01 {
                    Text(impact.formatted(.number.precision(.fractionLength(0...2)).sign(strategy: .always(includingZero: false))))
                        .font(.footnote.weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(impact > 0 ? .green : .red)
                }
            }
            Spacer()
            CoefficientBadge(coefficient: grade.coefficient, tint: tint)
            VStack(alignment: .trailing, spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: 0) {
                    switch grade.score {
                    case .graded(let score):
                        Text(score, format: .number.precision(.fractionLength(0...2)))
                            .font(.title3.weight(.semibold))
                        Text("/\(grade.maximum.formatted(.number.precision(.fractionLength(0...2))))")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    case .absent:
                        Text("Abs.")
                    case .exempt:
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
