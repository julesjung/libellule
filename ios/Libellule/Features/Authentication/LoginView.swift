//
//  LoginView.swift
//  Libellule
//
//  Created by Jules on 05/08/2026.
//

import SwiftUI
import LibelluleKit

struct LoginView: View {
    @Environment(\.syncService) private var sync
    
    private let onLogin: (AppParameters) -> Void
    
    @State private var url: String = ""
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var failure: AppFailure?
    @State private var isLoading = false
    @FocusState private var focusedField: Field?
    
    private enum Field {
        case url, username, password
    }
    
    init(url: String = "", onLogin: @escaping (AppParameters) -> Void) {
        self.onLogin = onLogin
        self._url = State(initialValue: url)
    }
    
    private var canSubmit: Bool {
        !isLoading && !url.isEmpty && !username.isEmpty && !password.isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Image(systemName: "link")
                        TextField("URL de l'instance PRONOTE", text: $url)
                            .focused($focusedField, equals: .url)
                            .textContentType(.URL)
                            .keyboardType(.URL)
                            .submitLabel(.continue)
                            .onSubmit { focusedField = .username }
                    }
                } footer: {
                    Text("Ouvre PRONOTE dans ton navigateur et copie l'adresse de la page. Exemple : https://0123456a.index-education.net/pronote/eleve.html")
                }
                
                Section {
                    HStack {
                        Image(systemName: "person.crop.circle")
                        TextField("Nom d'utilisateur", text: $username)
                            .focused($focusedField, equals: .username)
                            .textContentType(.username)
                            .submitLabel(.continue)
                            .onSubmit { focusedField = .password }
                    }
                    HStack {
                        Image(systemName: "key")
                        SecureField("Mot de passe", text: $password)
                            .focused($focusedField, equals: .password)
                            .textContentType(.password)
                            .submitLabel(.done)
                            .onSubmit { login() }
                    }
                } footer: {
                    Text("Les mêmes que sur le site de PRONOTE, avec un compte élève. Ils restent sur cet appareil.")
                }
                
                if let failure {
                    Section {
                        Label(failure.message, systemImage: "exclamationmark.triangle")
                            .foregroundStyle(.red)
                        ShareLink("Signaler le problème", item: failure.fullReport)
                    }
                }
            
                Section {
                    Button(action: login) {
                        HStack {
                            if isLoading { ProgressView() }
                            Text("Connexion")
                        }
                    }
                    .disabled(!canSubmit)
                }
            }
            .autocorrectionDisabled(true)
            .textInputAutocapitalization(.never)
            .navigationTitle("Connexion")
        }
    }
    
    private func login() {
        guard canSubmit else { return }
        isLoading = true
        failure = nil
        
        Task {
            defer { isLoading = false }
            do {
                onLogin(try await sync.login(url: url, username: username, password: password))
            } catch {
                failure = AppFailure(error)
            }
        }
    }
}
