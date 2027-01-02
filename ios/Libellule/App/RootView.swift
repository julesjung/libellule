//
//  RootView.swift
//  Libellule
//
//  Created by Jules on 10/08/2026.
//

import SwiftUI

struct RootView: View {
    @Environment(\.syncService) private var sync
    @State private var appParameters = AppParameters.load()
    @State private var currentTab = AppTab.timetable
    @State private var showingLogin = false
    @State private var logoutFailed = false
    @State private var session = 0
    
    var body: some View {
        if let appParameters, let dates = appParameters.dates {
            tabs(appParameters: appParameters, dates: dates)
                .id(session)
                .environment(\.showLogin) { showingLogin = true }
                .environment(\.signOut) { signOut() }
                .sheet(isPresented: $showingLogin) {
                    LoginView(url: appParameters.instanceUrl) {
                        self.appParameters = $0
                        session += 1
                        showingLogin = false
                    }
                }
        } else {
            LoginView { self.appParameters = $0 }
        }
    }
    
    @ViewBuilder
    func tabs(appParameters: AppParameters, dates: ClosedRange<Date>) -> some View {
        TabView(selection: $currentTab) {
            Tab("Emploi du temps", systemImage: "calendar.day.timeline.left", value: AppTab.timetable) {
                TimetableView(datesRange: dates)
            }
            
            Tab("Notes", systemImage: "graph.2d", value: AppTab.grades) {
                GradesView(periodNames: appParameters.periods, defaultPeriod: appParameters.defaultPeriod)
            }
            
            Tab("Devoirs", systemImage: "checkmark.square", value: AppTab.homework) {
                HomeworkView(datesRange: dates)
            }
        }
    }
    
    private func signOut() {
        Task {
            do {
                try await sync.logout()
                appParameters = nil
            } catch {
                logoutFailed = true
            }
        }
    }
}

enum AppTab {
    case timetable, homework, grades
}
