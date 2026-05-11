//
//  LaunchView.swift
//  DesafioIngresso
//
//  Sobreposição no `DesafioIngressoApp` até o `ComingSoonViewModel` atingir `.loaded` ou `.failed`.

import SwiftUI

struct LaunchView: View {
    var body: some View {
        ZStack {
            Color(red: 0.07, green: 0.07, blue: 0.07)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Image(systemName: "film.stack")
                    .font(.system(size: 56))
                    .foregroundStyle(Color(red: 1.0, green: 0.55, blue: 0.0))
                Text("DesafioIngresso")
                    .font(.title.weight(.bold))
                    .foregroundStyle(.primary)
                ProgressView()
                    .tint(Color(red: 1.0, green: 0.55, blue: 0.0))
                    .scaleEffect(1.15)
            }
        }
    }
}
