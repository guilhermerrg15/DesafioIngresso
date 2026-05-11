//
//  EmptyStateView.swift
//  DesafioIngresso
//
//  Lista vazia após busca/filtros — distinto de “ainda em load”.

import SwiftUI

struct EmptyStateView: View {
    var expandToFill: Bool = true

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.title2)
                .foregroundStyle(.secondary)
            Text("Nenhum filme encontrado")
                .font(.headline)
            Text("Tente buscar por outro nome ou remova os filtros.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: expandToFill ? .infinity : nil)
        .accessibilityIdentifier(ComingSoonAccessibilityID.empty)
    }
}
