//
//  GradesView.swift
//  Libellule
//
//  Created by Jules on 20/07/2026.
//

import SwiftUI
import SwiftData
import LibelluleKit

struct GradesView: View {
    @Environment(\.syncService) private var sync
    @State private var selectedPeriod: String
    @State private var selectedAssignment: Assignment?
    @State private var collapsed: Set<GradeSubject.ID> = []
    @Query private var periods: [CachedPeriod]
    
    init(defaultPeriod: String) {
        selectedPeriod = defaultPeriod
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if let grades = self.periods.first(where: { $0.name == selectedPeriod }) {
                    gradesList(assignments: grades.assignments)
                } else {
                    ContentUnavailableView("Pas de notes", systemImage: "graph.2d", description: Text("Les notes de cette période apparaîtront ici"))
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Picker("Période", selection: $selectedPeriod) {
                        ForEach(periods, id: \.name) { period in
                            Text(period.name).tag(period)
                        }
                    }
                }
            }
            .task {
                await sync.refreshGradesIfStale(selectedPeriod)
            }
        }
    }
    
    @ViewBuilder
    func gradesList(assignments: [Assignment]) -> some View {
        let groupedBySubject = Dictionary(grouping: assignments, by: \.subject)
        let averages = {
            var averages = [GradeSubject: Decimal]()
            for (subject, assignments) in groupedBySubject {
                averages[subject] = average(assignments: assignments)
            }
            return averages
        }()
        
        List {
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
            
            ForEach(groupedBySubject.sorted { $0.key.name < $1.key.name }, id: \.key) { subject, assignments in
                Section {
                    if !collapsed.contains(subject.id) {
                        ForEach(assignments.sorted { $0.date > $1.date }, id: \.id) { assignment in
                            Button {
                                selectedAssignment = assignment
                            } label: {
                                assignmentListItem(assignment: assignment)
                            }
                            .foregroundStyle(.primary)
                        }
                    }
                } header: {
                    Button {
                        withAnimation {
                            if collapsed.remove(subject.id) == nil {
                                collapsed.insert(subject.id)
                            }
                        }
                    } label: {
                        HStack {
                            Text(subject.name)
                            Spacer()
                            Text(averages[subject]!, format: .number.precision(.fractionLength(0...2)))
                            Image(systemName: "chevron.right")
                                .rotationEffect(.degrees(collapsed.contains(subject.id) ? 0 : 90))
                                .foregroundStyle(.accent)
                                .font(.caption)
                        }
                    }
                    .buttonStyle(.plain)
                }
                .listSectionSeparator(.visible)
            }
        }
        .listStyle(.plain)
        .refreshable {
            await sync.refreshGrades(selectedPeriod)
        }
        .sheet(item: $selectedAssignment) { assignment in
            GradeDetails(assignment: assignment)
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
    
    @ViewBuilder
    func assignmentListItem(assignment: Assignment) -> some View {
        HStack {
            VStack(alignment: .leading) {
                if !assignment.label.isEmpty {
                    Text(assignment.label)
                    Text(FFIDate.date.date(from: assignment.date)!, format: .dateTime.weekday(.wide).day().month(.wide)).font(.caption)
                } else {
                    Text(FFIDate.date.date(from: assignment.date)!, format: .dateTime.weekday(.wide).day().month(.wide))
                }
            }
            Spacer()
            switch assignment.grade {
            case .graded(let grade):
                HStack(alignment: .lastTextBaseline, spacing: 0) {
                    Text(grade).font(.headline)
                    Text("/\(assignment.scale)").font(.headline).foregroundStyle(.secondary)
                }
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
}
