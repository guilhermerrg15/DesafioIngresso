//
//  LoadingStateView.swift
//  DesafioIngresso
//
//  Ecrã cheio enquanto `movies` está vazio e o pedido à API ainda decorre.

import SwiftUI

struct LoadingStateView: View {
    var body: some View {
        VStack(spacing: 12) {
            ProgressView()
                .tint(Color(red: 1.0, green: 0.55, blue: 0.0))
                .scaleEffect(1.2)
            Text("Carregando filmes…")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityIdentifier(ComingSoonAccessibilityID.loading)
    }
}
