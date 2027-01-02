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
    @Query private var periods: [CachedPeriod]
    private let periodNames: [String]
    
    init(periodNames: [String], defaultPeriod: String) {
        self.periodNames = periodNames
        selectedPeriod = defaultPeriod
    }
    
    private var period: CachedPeriod? {
        periods.first { $0.name == selectedPeriod }
    }
    
    var body: some View {
        NavigationStack {
            SyncedContent(key: SyncKey.grades(selectedPeriod), isCached: period != nil) {
                await sync.refreshGrades(selectedPeriod)
            } content: {
                if let period, !period.subjects.isEmpty {
                    GradesList(period: period) {
                        await sync.refreshGrades(selectedPeriod)
                    }
                } else {
                    ContentUnavailableView(
                        "Pas de notes",
                        systemImage: "graph.2d",
                        description: Text("Les notes de cette période apparaîtront ici")
                    )
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Picker("Période", selection: $selectedPeriod) {
                        ForEach(periodNames, id: \.self) { name in
                            Text(name).tag(name)
                        }
                    }
                }
            }
            .task(id: selectedPeriod) {
                await sync.refreshGradesIfStale(selectedPeriod)
            }
        }
    }
}
