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
    @Query private var grades: [CachedPeriod]
    let defaultPeriod: String
    @State private var selectedAssignment: Assignment?
    @State private var collapsed: Set<GradeSubject.ID> = []

    init(defaultPeriod: String) {
        self.defaultPeriod = defaultPeriod
        self._grades = Query(FetchDescriptor<CachedPeriod>(predicate: #Predicate { $0.name == defaultPeriod }))
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if let grades = self.grades.first {
                    gradesList(assignments: grades.assignments)
                } else {
                    ContentUnavailableView("Pas de notes", systemImage: "graph.2d", description: Text("Les notes de cette période apparaîtront ici"))
                }
            }
            .task {
                await sync.refreshGradesIfStale(defaultPeriod)
            }
            .refreshable {
                await sync.refreshGrades(defaultPeriod)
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
            VStack {
                Text("Moyenne générale estimée")
                HStack(alignment: .lastTextBaseline, spacing: 4) {
                    Text(overallAverage(averages: Array(averages.values)), format: .number.precision(.fractionLength(0...2))).font(.system(size: 48, weight: .bold, design: .rounded))
                    Text("/20").font(.system(size: 32)).foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            .listRowBackground(Color.clear)
            .accessibilityElement(children: .combine)
            
            ForEach(groupedBySubject.sorted { $0.key.name < $1.key.name }, id: \.key) { subject, assignments in
                Section {
                    if !collapsed.contains(subject.id) {
                        ForEach(assignments.sorted { $0.date < $1.date }, id: \.id) { assignment in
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
                        }
                    }
                    .foregroundStyle(.secondary)
                    .fontWeight(.semibold)
                }
            }
        }
        .listStyle(.sidebar)
        .sheet(item: $selectedAssignment) { assignment in
            assignmentDetails(assignment: assignment)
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
                    Text(assignment.date).font(.caption)
                } else {
                    Text(assignment.date)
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
    
    @ViewBuilder
    func assignmentDetails(assignment: Assignment) -> some View {
        NavigationStack {
            VStack {
                List {
                    Section {
                        VStack(spacing: 16) {
                            HStack(alignment: .lastTextBaseline, spacing: 4) {
                                switch assignment.grade {
                                case .graded(let grade):
                                    Text(grade).font(.system(size: 48, weight: .bold, design: .rounded))
                                    Text("/\(assignment.scale)").font(.system(size: 32)).foregroundStyle(.secondary)
                                    HStack(alignment: .lastTextBaseline, spacing: 2) {
                                        Image(systemName: "multiply")
                                        Text(assignment.coefficient, format: .number.precision(.fractionLength(0...2)))
                                    }
                                    .font(.title2.weight(.semibold))
                                    .foregroundStyle(.accent)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 4)
                                    .background(Color(.secondarySystemGroupedBackground), in: .capsule)
                                    .padding(.leading, 8)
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
                        .frame(maxWidth: .infinity)
                        .listRowBackground(Color.clear)
                        .accessibilityElement(children: .combine)
                    }
                    
                    Section {
                        if !assignment.label.isEmpty {
                            LabeledContent("Titre") {
                                Text(assignment.label)
                            }
                        }
                        
                        LabeledContent("Date") {
                            Text(assignment.date)
                        }
                        
                        LabeledContent("Moyenne du groupe") {
                            Text("\(assignment.average)/\(assignment.scale)")
                        }
                        
                        LabeledContent("Note la plus haute") {
                            Text("\(assignment.maxGrade)/\(assignment.scale)")
                        }
                        
                        LabeledContent("Note la plus basse") {
                            Text("\(assignment.minGrade)/\(assignment.scale)")
                        }
                        
                        if assignment.optional {
                            Text("Devoir facultatif")
                        }
                        
                        if assignment.bonus {
                            Text("Note bonus")
                        }
                        
                        if assignment.normalized {
                            Text("Note ramenée sur 20 dans le calcul de la moyenne")
                        }
                    }
                }
            }
            .navigationTitle(Text(assignment.subject.name))
            .navigationBarTitleDisplayMode(.inline)
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
            .toolbar {
                ToolbarItem {
                    Button(role: .close) {
                        selectedAssignment = nil
                    }
                }
            }
        }
    }
}
