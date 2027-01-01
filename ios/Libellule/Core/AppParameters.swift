//
//  AppParameters.swift
//  Libellule
//
//  Created by Jules on 01/09/2026.
//

import SwiftUI

extension EnvironmentValues {
    @Entry var showLogin: @MainActor () -> Void = {}
    @Entry var signOut: @MainActor () -> Void = {}
}

nonisolated struct AppParameters: Codable {
    var instanceUrl: String
    var periods: [String]
    var defaultPeriod: String
    var startDate: String
    var endDate: String
    
    private static let key = "app"
    
    var dates: ClosedRange<Date>? {
        guard let start = FFIDate.date.date(from: startDate),
              let end = FFIDate.date.date(from: endDate) else { return nil }
        return start...end
    }
    
    static func load() -> AppParameters? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(AppParameters.self, from: data)
    }
    
    func save() throws {
        UserDefaults.standard.set(try JSONEncoder().encode(self), forKey: Self.key)
    }
    
    static func delete() {
        UserDefaults.standard.removeObject(forKey: key)
    }
}
