//
//  AppFailure.swift
//  Libellule
//
//  Created by Jules Jung on 01/01/2027.
//

import Foundation
import LibelluleKit

nonisolated struct AppFailure: Error, Equatable {
    let message: String
    let report: String
    var needsLogin = false
    var isSessionExpired = false
    
    init(message: String, report: String, needsLogin: Bool = false) {
        self.message = message
        self.report = report
        self.needsLogin = needsLogin
    }
    
    init(_ error: any Error) {
        if let failure = error as? AppFailure {
            self = failure
            return
        }
        
        self.init(message: "Une erreur inattendue est survenue.", report: "[App] \(type(of: error))")
    }
    
    static let notLoggedIn = AppFailure(
        message: "Reconnecte-toi pour mettre à jour tes données.",
        report: "[App] no saved credentials",
        needsLogin: true
    )
    
    var fullReport: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"
        let system = ProcessInfo.processInfo.operatingSystemVersionString
        
        return """
        Libellule \(version) (\(build)), iOS \(system)
        \(Date.now.formatted(.iso8601))
        \(report)
        """
    }
}
