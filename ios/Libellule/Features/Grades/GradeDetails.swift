//
//  GradeDetails.swift
//  Libellule
//
//  Created by Jules Jung on 30/12/2026.
//

import SwiftUI
import LibelluleKit

struct GradeDetails: View {
    @Environment(\.dismiss) private var dismiss
    let assignment: Assignment
    
    var body: some View {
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
                        .listRowSeparator(.hidden)
                        .accessibilityElement(children: .combine)
                    }
                    .padding()
                    
                    Section {
                        if !assignment.label.isEmpty {
                            LabeledContent("Titre") {
                                Text(assignment.label)
                            }
                        }
                        
                        LabeledContent("Date") {
                            Text(FFIDate.date.date(from: assignment.date)!, format: .dateTime.weekday(.wide).day().month(.wide))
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
                .listStyle(.plain)
            }
            .navigationTitle(Text(assignment.subject.name))
            .navigationBarTitleDisplayMode(.inline)
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
            .toolbar {
                ToolbarItem {
                    Button(role: .close) {
                        dismiss()
                    }
                }
            }
        }
    }
}
