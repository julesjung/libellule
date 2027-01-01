//
//  ClassRangeView.swift
//  Libellule
//
//  Created by Jules Jung on 30/12/2026.
//

import SwiftUI
import LibelluleKit

struct ClassRangeMetrics {
    let maximum: Double
    let score: Double?
    let groupAverage: Double?
    let groupHighest: Double?
    let groupLowest: Double?
    
    init(grade: Grade) {
        self.maximum = (grade.maximum as NSDecimalNumber).doubleValue
        if case .graded(let score) = grade.score {
            self.score = (score as NSDecimalNumber).doubleValue
        } else {
            self.score = nil
        }
        if case .graded(let score) = grade.groupAverage {
            self.groupAverage = (score as NSDecimalNumber).doubleValue
        } else {
            self.groupAverage = nil
        }
        if case .graded(let score) = grade.groupHighest {
            self.groupHighest = (score as NSDecimalNumber).doubleValue
        } else {
            self.groupHighest = nil
        }
        if case .graded(let score) = grade.groupLowest {
            self.groupLowest = (score as NSDecimalNumber).doubleValue
        } else {
            self.groupLowest = nil
        }
    }
    
    init(subject: GradeSubject) {
        self.maximum = 20
        if case .graded(let score) = subject.average {
            self.score = (score as NSDecimalNumber).doubleValue
        } else {
            self.score = nil
        }
        if case .graded(let score) = subject.groupAverage {
            self.groupAverage = (score as NSDecimalNumber).doubleValue
        } else {
            self.groupAverage = nil
        }
        if case .graded(let score) = subject.highestAverage {
            self.groupHighest = (score as NSDecimalNumber).doubleValue
        } else {
            self.groupHighest = nil
        }
        if case .graded(let score) = subject.lowestAverage {
            self.groupLowest = (score as NSDecimalNumber).doubleValue
        } else {
            self.groupLowest = nil
        }
    }
}

struct ClassRangeView: View {
    let metrics: ClassRangeMetrics
    let tint: Color
    
    var body: some View {
        VStack(spacing: 8) {
            GeometryReader { geometry in
                let x = { (value: Double) -> CGFloat in
                    geometry.size.width * min(max(value / metrics.maximum, 0), 1)
                }
                
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color(.separator))
                        .frame(height: 6)
                    if let groupLowest = metrics.groupLowest, let groupHighest = metrics.groupHighest {
                        Capsule()
                            .fill(tint.opacity(0.4))
                            .frame(width: x(groupHighest) - x(groupLowest), height: 6)
                            .offset(x: x(groupLowest))
                    }
                    if let groupAverage = metrics.groupAverage {
                        Capsule()
                            .fill(Color.primary)
                            .frame(width: 3, height: 18)
                            .offset(x: x(groupAverage) - 1.5)
                    }
                    if let score = metrics.score {
                        Circle()
                            .fill(tint)
                            .overlay(Circle().strokeBorder(Color(.secondarySystemGroupedBackground), lineWidth: 2))
                            .frame(width: 16, height: 16)
                            .offset(x: x(score) - 8)
                    }
                }
                .frame(maxHeight: .infinity)
            }
            .frame(height: 20)
            
            if let groupLowest = metrics.groupLowest, let groupHighest = metrics.groupHighest, let groupAverage = metrics.groupAverage {
                HStack {
                    Text("Min. \(groupLowest.formatted(.number.precision(.fractionLength(0...2))))")
                    Spacer()
                    Text("Moy. \(groupAverage.formatted(.number.precision(.fractionLength(0...2))))")
                    Spacer()
                    Text("Max. \(groupHighest.formatted(.number.precision(.fractionLength(0...2))))")
                }
                .font(.footnote)
                .foregroundStyle(.secondary)
                .monospacedDigit()
            }
        }
    }
}
