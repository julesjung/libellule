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
    
    var body: some View {
        NavigationStack {
            Group {
                if let period = self.periods.first(where: { $0.name == selectedPeriod }) {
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
