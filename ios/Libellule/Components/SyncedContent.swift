//
//  SyncedContent.swift
//  Libellule
//
//  Created by Jules Jung on 02/01/2027.
//

import SwiftUI

struct SyncedContent<Content: View>: View {
    let key: String
    let isCached: Bool
    let refresh: () async -> Void
    @ViewBuilder let content: () -> Content
    
    private var failure: AppFailure? { SyncStatus.shared.failures[key] }
    
    var body: some View {
        if isCached {
            content()
                .safeAreaInset(edge: .top) {
                    if let failure {
                        FailureBanner(failure: failure, refresh: refresh)
                    }
                }
        } else if let failure {
            ContentUnavailableView {
                Label("Mise à jour impossible", systemImage: "exclamationmark.triangle")
            } description: {
                Text(failure.message)
            } actions: {
                FailureActions(failure: failure, refresh: refresh)
            }
        } else {
            ProgressView("Chargement...")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

private struct FailureBanner: View {
    let failure: AppFailure
    let refresh: () async -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Données peut-être anciennes. \(failure.message)")
                .font(.footnote)
            HStack {
                FailureActions(failure: failure, refresh: refresh)
            }
            .controlSize(.small)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }
}

private struct FailureActions: View {
    let failure: AppFailure
    let refresh: () async -> Void
    
    @Environment(\.showLogin) private var showLogin
    @State private var isRefreshing = false
    
    var body: some View {
        if failure.needsLogin {
            Button("Se reconnecter", action: showLogin)
                .buttonStyle(.borderedProminent)
        } else {
            Button(isRefreshing ? "Chargement..." : "Réessayer") {
                isRefreshing = true
                Task {
                    await refresh()
                    isRefreshing = false
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(isRefreshing)
        }
        
        ShareLink("Signaler", item: failure.fullReport)
            .buttonStyle(.bordered)
    }
}
