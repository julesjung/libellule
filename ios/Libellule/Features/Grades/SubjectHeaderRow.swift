//
//  SubjectHeaderRow.swift
//  Libellule
//
//  Created by Jules Jung on 30/12/2026.
//

import SwiftUI
import LibelluleKit

struct SubjectHeaderRow: View {
    let subject: GradeSubject
    let isCollapsed: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button {
            onTap()
        } label: {
            HStack {
                Text(subject.name)
                Spacer()
                if case .graded(let average) = subject.average {
                    Text(average, format: .number.precision(.fractionLength(0...2)))
                }
                Image(systemName: "chevron.right")
                    .rotationEffect(.degrees(isCollapsed ? 0 : 90))
                    .foregroundStyle(.accent)
                    .font(.caption)
            }
        }
        .buttonStyle(.plain)
    }
}
