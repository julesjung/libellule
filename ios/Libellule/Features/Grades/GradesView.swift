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
                    ContentUnavailableView("Pas de notes", systemImage: "graph.2d", description: Text("Aucune note pour cette période"))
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
                Section(subject.name) {
                    ForEach(assignments.sorted { $0.date < $1.date }, id: \.id) { assignment in
                        Text(assignment.label)
                    }
                }
            }
        }
    }
}
