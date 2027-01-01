//
//  CachedPeriod.swift
//  Libellule
//
//  Created by Jules Jung on 24/10/2026.
//

import Foundation
import SwiftData
import LibelluleKit

extension Grade: @retroactive Identifiable {}
extension GradeSubject: @retroactive Identifiable {}

@Model
final class CachedPeriod {
    @Attribute(.unique) var name: String
    var subjects: [GradeSubject]
    var fetchedAt: Date

    init(periodName: String, period: GradePeriod, fetchedAt: Date = .now) {
        self.name = periodName
        self.subjects = period.subjects
        self.fetchedAt = fetchedAt
    }
}

extension Collection where Element == Grade {
    var weightedAverage: Decimal? {
        let weight: Decimal = reduce(0) {
            if case .graded(_) = $1.score {
                if $1.normalized {
                    return $0 + $1.coefficient
                } else {
                    return $0 + $1.coefficient * $1.maximum / 20
                }
                
            } else {
                return $0
            }
        }
        guard weight > 0 else { return nil }
        return reduce(0) {
            if case .graded(let score) = $1.score {
                if $1.normalized {
                    return $0 + score * $1.coefficient * 20 / $1.maximum / weight
                } else {
                    return $0 + score * $1.coefficient / weight
                }
            } else {
                return $0
            }
        }
    }
}

extension Collection where Element == GradeSubject {
    var overallAverage: Decimal? {
        let weight: Decimal = reduce(0) {
            if case .graded(_) = $1.average {
                return $0 + 1
            } else {
                return $0
            }
        }
        guard weight > 0 else { return nil }
        return reduce(0) {
            if case .graded(let average) = $1.average {
                return $0 + average / weight
            } else {
                return $0
            }
        }
    }
}

extension GradeSubject {
    func averageImpact(of grade: Grade) -> Decimal? {
        let others = grades.filter { $0.id != grade.id }
        guard let before = others.weightedAverage,
        let after = grades.weightedAverage else { return nil }
        return after - before
    }
}

