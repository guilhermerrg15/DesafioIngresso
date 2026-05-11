//
//  PosterPlaceholder.swift
//  DesafioIngresso
//
//  Requisito do desafio: filmes podem vir sem poster — usamos isto na grelha e no detalhe.

import SwiftUI

struct PosterPlaceholder: View {
    var body: some View {
        ZStack {
            Color(white: 0.22)
            Image(systemName: "film.stack")
                .font(.largeTitle)
                .foregroundStyle(.white.opacity(0.35))
        }
    }
}
