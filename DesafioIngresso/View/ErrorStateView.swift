//
//  ErrorStateView.swift
//  DesafioIngresso
//
//  Estado de falha de rede/API; o `retry` volta a chamar `ComingSoonViewModel.load()`.

import SwiftUI

struct ErrorStateView: View {
    let message: String
    let retry: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "wifi.exclamationmark")
                .font(.largeTitle)
                .foregroundStyle(Color(red: 1.0, green: 0.55, blue: 0.0))
            Text("Não foi possível carregar os filmes.")
                .font(.headline)
                .multilineTextAlignment(.center)
            Text(message)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Button("Tentar novamente", action: retry)
                .buttonStyle(.borderedProminent)
                .tint(Color(red: 1.0, green: 0.55, blue: 0.0))
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityIdentifier(ComingSoonAccessibilityID.error)
    }
}
