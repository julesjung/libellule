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
    
    init(defaultPeriod: String) {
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
}
