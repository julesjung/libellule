//
//  GradesList.swift
//  Libellule
//
//  Created by Jules Jung on 30/12/2026.
//

import SwiftUI
import LibelluleKit

struct GradesList: View {
    let period: CachedPeriod
    let onRefresh: () async -> Void
    
    @State private var expandedGrade: String?
    @State private var collapsed: Set<GradeSubject.ID> = []
        
    var body: some View {
        List {
            if let overallAverage = period.subjects.overallAverage {
                average(overallAverage: overallAverage)
            }
            
            ForEach(period.subjects.sorted { $0.name < $1.name }, id: \.id) { subject in
                Section {
                    if !collapsed.contains(subject.id) {
                        ForEach(subject.grades.sorted { $0.date > $1.date }, id: \.id) { grade in
                            let impact = subject.averageImpact(of: grade)
                            let tint = Color(hex: subject.color)
                            let isExpanded = expandedGrade == grade.id
                            
                            GradeRow(grade: grade, impact: impact, tint: tint, isExpanded: isExpanded) {
                                withAnimation {
                                    toggleExpansion(of: grade)
                                }
                            }
                        }
                    } else {
                        ClassRangeView(metrics: ClassRangeMetrics(subject: subject), tint: Color(hex: subject.color))
                    }
                } header: {
                    SubjectHeaderRow(subject: subject, isCollapsed: collapsed.contains(subject.id)) {
                        withAnimation {
                            if collapsed.remove(subject.id) == nil {
                                collapsed.insert(subject.id)
                            }
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .refreshable {
            await onRefresh()
        }
    }
    
    private func average(overallAverage: Decimal) -> some View {
        Section {
            HStack(alignment: .lastTextBaseline, spacing: 4) {
                Text(overallAverage, format: .number.precision(.fractionLength(0...2))).font(.system(size: 48, weight: .bold, design: .rounded))
                Text("/20").font(.system(size: 32)).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .accessibilityElement(children: .combine)
        }
        .padding()
    }
    
    private func toggleExpansion(of grade: Grade) {
        if expandedGrade == grade.id {
            expandedGrade = nil
        } else {
            expandedGrade = grade.id
        }
    }
}
