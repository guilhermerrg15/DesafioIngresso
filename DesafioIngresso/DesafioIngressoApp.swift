//
//  DesafioIngressoApp.swift
//  DesafioIngresso
//
//  Ponto de entrada: tema escuro + launch até a primeira resposta da API (evita tela vazia no arranque).

import SwiftUI

@main
@MainActor
struct DesafioIngressoApp: App {
    @State private var comingSoonViewModel = UITestAppConfiguration.makeComingSoonViewModel()
    @State private var launchVisible = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                ComingSoonView(viewModel: comingSoonViewModel)
                    .preferredColorScheme(.dark)

                if launchVisible {
                    LaunchView()
                        .transition(.opacity)
                        .zIndex(1)
                }
            }
            .animation(.easeOut(duration: 0.28), value: launchVisible)
            .onChange(of: comingSoonViewModel.phase) { oldPhase, newPhase in
                switch newPhase {
                case .loaded, .failed:
                    launchVisible = false
                case .idle where oldPhase == .loading:
                    // Primeiro load cancelado (sem lista ainda): esconder launch para mostrar o loading interno
                    launchVisible = false
                case .idle, .loading:
                    break
                }
            }
        }
    }
}
