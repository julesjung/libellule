//
//  DayView.swift
//  Libellule
//
//  Created by Jules on 31/08/2026.
//

import SwiftUI
import SwiftData

struct DayView: View {
    let date: String
    @Query private var days: [CachedDay]
    @Environment(\.syncService) private var sync
    
    init(date: String) {
        self.date = date
        _days = Query(filter: #Predicate<CachedDay> { $0.date == date })
    }
    
    var body: some View {
        SyncedContent(key: SyncKey.day(date), isCached: !days.isEmpty) {
            await sync.refreshDay(date)
        } content: {
            LessonList(lessons: days.first?.lessons.sorted { $0.start < $1.start } ?? [])
        }
        .refreshable {
            await sync.refreshDay(date)
        }
    }
}
