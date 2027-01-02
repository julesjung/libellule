//
//  TimetableView.swift
//  Libellule
//
//  Created by Jules on 05/08/2026.
//

import SwiftUI
import LibelluleKit

struct TimetableView: View {
    @Environment(\.syncService) private var sync
    
    @State private var visibleDate: ScrollPosition
    @State private var isScrolling = false
    
    @State private var showingDatePicker = false
    @State private var temporarySelection: Date

    private let datesRange: ClosedRange<Date>
    private let dates: [String]
    
    private var dateBinding: Binding<Date> {
        Binding<Date>(
            get: {
                FFIDate.date.date(from: visibleDate.viewID as! String)!
            },
            set: { newValue in
                visibleDate = ScrollPosition(id: FFIDate.date.string(from: newValue))
            }
        )
    }
    
    init(datesRange: ClosedRange<Date>) {
        self.datesRange = datesRange
        
        var dates: [String] = []
        let calendar = Calendar.current
        
        var currentDate = calendar.startOfDay(for: datesRange.lowerBound)
        let end = calendar.startOfDay(for: datesRange.upperBound)
        
        while currentDate <= end {
            dates.append(FFIDate.date.string(from: currentDate))
            guard let nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) else { break }
            currentDate = nextDate
        }
        
        self.dates = dates
        
        let today = min(max(Date.now, datesRange.lowerBound), datesRange.upperBound)
        self.temporarySelection = today
        self._visibleDate = State(initialValue: .init(id: FFIDate.date.string(from: today)))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView(.horizontal) {
                LazyHStack(spacing: 0) {
                    ForEach(dates, id: \.self) { date in
                        DayView(date: date)
                            .padding(.horizontal)
                            .containerRelativeFrame(.horizontal)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollPosition($visibleDate)
            .scrollIndicators(.hidden)
            .navigationTitle(dateBinding.wrappedValue.formatted(.dateTime.weekday(.wide)).localizedCapitalized)
            .navigationSubtitle(dateBinding.wrappedValue.formatted(date: .long, time: .omitted))
            .navigationBarTitleDisplayMode(.inline)
            .onScrollPhaseChange({ _, phase in
                isScrolling = phase != .idle
            })
            .task(id: isScrolling ? nil : dateBinding.wrappedValue) {
                guard !isScrolling else { return }
                await sync.refreshDayIfStale(FFIDate.date.string(from: dateBinding.wrappedValue))
            }
            .toolbarTitleMenu {
                Button("Choisir une date", systemImage: "calendar") {
                    temporarySelection = dateBinding.wrappedValue
                    showingDatePicker = true
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    AccountButton()
                }
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        MenuView(date: dateBinding.wrappedValue)
                    } label: {
                        Label("Menu de la cantine", systemImage: "menucard")
                    }
                }
            }
            .sheet(isPresented: $showingDatePicker) {
                NavigationStack {
                    SingleDateCalendarView(selection: $temporarySelection, in: datesRange)
                        .navigationTitle("Date")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .confirmationAction) {
                                Button(role: .confirm) {
                                    dateBinding.wrappedValue = temporarySelection
                                    showingDatePicker = false
                                }
                            }
                        }
                        .padding()
                }
                .presentationDetents([.medium])
            }
        }
    }
}
