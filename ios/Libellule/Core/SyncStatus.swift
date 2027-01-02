//
//  SyncStatus.swift
//  Libellule
//
//  Created by Jules Jung on 01/01/2027.
//

import Foundation

@MainActor @Observable
final class SyncStatus {
    static let shared = SyncStatus()
    
    private(set) var failures: [String: AppFailure] = [:]
    
    func record(_ failure: AppFailure?, for key: String) {
        failures[key] = failure
    }
    
    func reset() {
        failures = [:]
    }
}

nonisolated enum SyncKey {
    static func day(_ date: String) -> String { "day:\(date)" }
    static func homework(_ date: Date) -> String { "homework:\(FFIDate.date.string(from: date))" }
    static func menu(_ date: Date) -> String { "menu:\(FFIDate.date.string(from: date))" }
    static func grades(_ period: String) -> String { "grades:\(period)" }
}
