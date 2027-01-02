//
//  SyncService.swift
//  Libellule
//
//  Created by Jules on 24/08/2026.
//

import SwiftUI
import SwiftData
import LibelluleKit

extension EnvironmentValues {
    @Entry var syncService: SyncService = .shared
}

@ModelActor
actor SyncService {
    private var client: Client?
    private var building: Task<Client, any Error>?
    private var rejection: AppFailure?
    private var account = 0
    
    static let shared = SyncService(modelContainer: Store.container)
    
    // MARK: - Session
    
    private func currentClient() async throws -> Client {
        if let rejection { throw rejection }
        if let client { return client }
        if let building { return try await building.value }
        
        let started = account
        let task = Task { try await ClientFactory.make() }
        building = task
        
        do {
            let fresh = try await task.value
            guard started == account else { throw CancellationError() }
            building = nil
            client = fresh
            return fresh
        } catch {
            if started == account {
                building = nil
                let failure = AppFailure(error)
                if failure.needsLogin { rejection = failure }
            }
            throw error
        }
    }
    
    private func withClient<T: Sendable>(_ call: (Client) async throws -> T) async throws -> T {
        let started = account
        let current = try await currentClient()
        let value: T
        
        do {
            value = try await call(current)
        } catch where AppFailure(error).isSessionExpired {
            if client === current { client = nil }
            value = try await call(currentClient())
        }
        
        guard started == account else { throw CancellationError() }
        return value
    }
    
    private func refresh(_ key: String, _ work: () async throws -> Void) async {
        do {
            try await work()
            await SyncStatus.shared.record(nil, for: key)
        } catch is CancellationError {
            
        } catch {
            modelContext.rollback()
            await SyncStatus.shared.record(AppFailure(error), for: key)
        }
    }
    
    private func isFresh(_ fetchedAt: Date?) -> Bool {
        guard let fetchedAt else { return false }
        return Date.now.timeIntervalSince(fetchedAt) < 15 * 60
    }
    
    // MARK: - Acccount
    
    func login(url: String, username: String, password: String) async throws(AppFailure) -> AppParameters {
        do {
            let instance = try await Instance(url: url)
            let fresh = try await Client(instance: instance, username: username, password: password)
            let boundaryDates = fresh.boundaryDates()
            let parameters = AppParameters(
                instanceUrl: url,
                periods: fresh.periods(),
                defaultPeriod: fresh.defaultPeriod(),
                startDate: boundaryDates.start,
                endDate: boundaryDates.end
            )
            
            try await forgetAccount()
            try KeychainService.shared.save(value: username, forKey: "username")
            try KeychainService.shared.save(value: password, forKey: "password")
            try parameters.save()
            client = fresh
            
            return parameters
        } catch {
            throw AppFailure(error)
        }
    }
    
    func logout() async throws(AppFailure) {
        do {
            try await forgetAccount()
        } catch {
            throw AppFailure(error)
        }
    }
    
    private func forgetAccount() async throws {
        account += 1
        client = nil
        building = nil
        rejection = nil
        
        try KeychainService.shared.delete(forKey: "username")
        try KeychainService.shared.delete(forKey: "password")
        
        try deleteAll(CachedDay.self)
        try deleteAll(CachedHomework.self)
        try deleteAll(CachedMenu.self)
        try deleteAll(CachedPeriod.self)
        try modelContext.save()
        
        AppParameters.delete()
        await SyncStatus.shared.reset()
    }
    
    private func deleteAll<Model: PersistentModel>(_ type: Model.Type) throws {
        for model in try modelContext.fetch(FetchDescriptor<Model>()) {
            modelContext.delete(model)
        }
    }
    
    // MARK: - Timetable
    
    func refreshDayIfStale(_ date: String) async {
        let cached = try? modelContext.fetch(FetchDescriptor<CachedDay>(predicate: #Predicate { $0.date == date }))
        guard !isFresh(cached?.first?.fetchedAt) else { return }
        await refreshDay(date)
    }
    
    func refreshDay(_ date: String) async {
        await refresh(SyncKey.day(date)) {
            let timetable = try await withClient { try await $0.timetable(date: date) }
            
            for old in try modelContext.fetch(FetchDescriptor<CachedDay>(predicate: #Predicate { $0.date == date })) {
                modelContext.delete(old)
            }
            modelContext.insert(CachedDay(date: date, lessons: timetable.lessons.map(CachedLesson.init)))
            try modelContext.save()
        }
    }
    
    // MARK: - Homework
    
    func refreshHomeworkIfStale(_ date: Date) async {
        let cached = try? modelContext.fetch(FetchDescriptor<CachedHomework>(predicate: #Predicate { $0.date == date }))
        guard !isFresh(cached?.first?.fetchedAt) else { return }
        await refreshHomework(date)
    }
    
    func refreshHomework(_ date: Date) async {
        await refresh(SyncKey.homework(date)) {
            let homework = try await withClient { try await $0.homework(date: FFIDate.date.string(from: date)) }
            
            for old in try modelContext.fetch(FetchDescriptor<CachedHomework>(predicate: #Predicate { $0.date == date })) {
                modelContext.delete(old)
            }
            modelContext.insert(CachedHomework(date: date, homework: homework))
            try modelContext.save()
        }
    }
    
    // MARK: - Menu
    
    func refreshMenuIfStale(_ date: Date) async {
        let cached = try? modelContext.fetch(FetchDescriptor<CachedMenu>(predicate: #Predicate { $0.date == date }))
        guard !isFresh(cached?.first?.fetchedAt) else { return }
        await refreshMenu(date)
    }
    
    func refreshMenu(_ date: Date) async {
        await refresh(SyncKey.menu(date)) {
            let menu = try await withClient { try await $0.menu(date: FFIDate.date.string(from: date)) }
            
            for old in try modelContext.fetch(FetchDescriptor<CachedMenu>(predicate: #Predicate { $0.date == date })) {
                modelContext.delete(old)
            }
            modelContext.insert(CachedMenu(date: date, menu: menu))
            try modelContext.save()
        }
    }
    
    // MARK: - Grades
    
    func refreshGradesIfStale(_ periodName: String) async {
        let cached = try? modelContext.fetch(FetchDescriptor<CachedPeriod>(predicate: #Predicate { $0.name == periodName }))
        guard !isFresh(cached?.first?.fetchedAt) else { return }
        await refreshGrades(periodName)
    }
    
    func refreshGrades(_ periodName: String) async {
        await refresh(SyncKey.grades(periodName)) {
            let period = try await withClient { try await $0.grades(periodName: periodName) }
            
            for old in try modelContext.fetch(FetchDescriptor<CachedPeriod>(predicate: #Predicate { $0.name == periodName })) {
                modelContext.delete(old)
            }
            modelContext.insert(CachedPeriod(periodName: periodName, period: period))
            try modelContext.save()
        }
    }
}

