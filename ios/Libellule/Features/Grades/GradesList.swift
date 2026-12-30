//
//  GradesList.swift
//  Libellule
//
//  Created by Jules Jung on 30/12/2026.
//

import SwiftUI
import LibelluleKit

struct GradesList: View {
    let assignments: [Assignment]
    let onRefresh: () async -> Void
    
    @State private var expandedAssignment: String?
    @State private var collapsed: Set<GradeSubject.ID> = []
    
    var groupedBySubject: [GradeSubject: [Assignment]] { Dictionary(grouping: assignments, by: \.subject) }
    var averages: [GradeSubject: Decimal] {
        var averages = [GradeSubject: Decimal]()
        for (subject, assignments) in groupedBySubject {
            averages[subject] = average(assignments: assignments)
        }
        return averages
    }
    
    var body: some View {
        List {
            average
            
            ForEach(groupedBySubject.sorted { $0.key.name < $1.key.name }, id: \.key) { subject, assignments in
                Section {
                    if !collapsed.contains(subject.id) {
                        self.assignments(assignments: assignments)
                    }
                } header: {
                    SubjectHeaderRow(subject: subject, average: averages[subject]!, isCollapsed: collapsed.contains(subject.id)) {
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
    
    private var average: some View {
        Section {
            HStack(alignment: .lastTextBaseline, spacing: 4) {
                Text(overallAverage(averages: Array(averages.values)), format: .number.precision(.fractionLength(0...2))).font(.system(size: 48, weight: .bold, design: .rounded))
                Text("/20").font(.system(size: 32)).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .accessibilityElement(children: .combine)
        }
        .padding()
    }
    
    @ViewBuilder
    func assignments(assignments: [Assignment]) -> some View {
        ForEach(assignments.sorted { $0.date > $1.date }, id: \.id) { assignment in
            assignmentRow(assignment: assignment)
        }
    }
    
    @ViewBuilder
    func assignmentRow(assignment: Assignment) -> some View {
        GradeRow(assignment: assignment, isExpanded: expandedAssignment == assignment.id) {
            toggleExpansion(of: assignment)
        }
    }
    
    private func toggleExpansion(of assignment: Assignment) {
        if expandedAssignment == assignment.id {
            expandedAssignment = nil
        } else {
            expandedAssignment = assignment.id
        }
    }

    func overallAverage(averages: [Decimal]) -> Decimal {
        averages.reduce(0, +) / Decimal(averages.count)
    }
    
    func average(assignments: [Assignment]) -> Decimal {
        var sum: Decimal = 0
        var coefficients: Decimal = 0
        
        for assignment in assignments {
            guard var grade = parseGrade(grade: assignment.grade) else {
                continue
            }
            var coefficient = Decimal(Double(assignment.coefficient))
            
            let scale = try! Decimal(assignment.scale, format: .number.locale(Locale(identifier: "fr_FR")))
            
            if assignment.normalized {
                grade *= coefficient * 20 / scale
                coefficient *= 20
            } else {
                grade *= coefficient
                coefficient *= scale
            }
            
            sum += grade
            coefficients += coefficient
        }
        
        return sum / coefficients * 20
    }
    
    func parseGrade(grade: Grade) -> Decimal? {
        switch grade {
        case .graded(let grade):
            try? Decimal(grade, format: .number.locale(Locale(identifier: "fr_FR")))
        case .absent:
            nil
        case .exempted:
            nil
        case .notGraded:
            nil
        case .unfit:
            nil
        case .notSubmitted:
            nil
        case .absentZero:
            0.0
        case .notSubmittedZero:
            0.0
        }
    }
}
