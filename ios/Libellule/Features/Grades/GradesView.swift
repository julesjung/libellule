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

    init(defaultPeriod: String) {
        self.defaultPeriod = defaultPeriod
        self._grades = Query(FetchDescriptor<CachedPeriod>(predicate: #Predicate { $0.name == defaultPeriod }))
    }
    
    var body: some View {
        NavigationView {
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
        
        List {
            ForEach(groupedBySubject.sorted { $0.key.name < $1.key.name }, id: \.key) { subject, assignments in
                Section {
                    ForEach(assignments.sorted { $0.date < $1.date }, id: \.id) { assignment in
                        assignmentListItem(assignment: assignment)
                    }
                } header: {
                    HStack {
                        Text(subject.name)
                        Spacer()
                        Text("Moy.")
                    }
                }
            }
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
                HStack(spacing: 0.0) {
                    Text(grade)
                    Text("/\(assignment.scale)").foregroundStyle(.gray)
                }.monospaced()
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
        Text(assignment.label)
    }
}
