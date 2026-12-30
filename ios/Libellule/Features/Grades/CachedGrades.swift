//
//  CachedGrades.swift
//  Libellule
//
//  Created by Jules Jung on 24/10/2026.
//

import Foundation
import SwiftData
import LibelluleKit

extension Assignment: @retroactive Identifiable {}
extension GradeSubject: @retroactive Identifiable {}

@Model
final class CachedPeriod {
    @Attribute(.unique) var name: String
    var subjects: [GradeSubject]
    var assignments: [Assignment]
    var fetchedAt: Date

    init(period: String, grades: GradesData, fetchedAt: Date = .now) {
        self.name = period
        self.subjects = grades.subjects
        self.assignments = grades.assignments
        self.fetchedAt = fetchedAt
    }
}

