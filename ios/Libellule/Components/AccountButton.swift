//
//  AccountButton.swift
//  Libellule
//
//  Created by Jules Jung on 01/01/2027.
//

import SwiftUI

struct AccountButton: View {
    @Environment(\.signOut) private var signOut
    @State private var isConfirming = false
    
    var body: some View {
        Button("Compte", systemImage: "person.crop.circle") {
            isConfirming = true
        }
        .confirmationDialog("Compte", isPresented: $isConfirming) {
            Button("Se déconnecter", role: .destructive, action: signOut)
        } message: {
            Text("Tes identifiants et les données enregistrées sur cet appareil seront effacés.")
        }
    }
}
