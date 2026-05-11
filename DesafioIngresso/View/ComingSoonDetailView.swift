//
//  ComingSoonDetailView.swift
//  DesafioIngresso
//
//  Detalhe + partilha (README); o mesmo `ViewModel` da lista garante favorito coerente ao voltar.

import SwiftUI

struct ComingSoonDetailView: View {
    let viewModel: ComingSoonViewModel
    let movie: ComingSoonMovie

    var body: some View {
        // Lê favoritos a partir do observable partilhado (não um `Bool` congelado no push).
        @Bindable var vm = viewModel
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                MovieDetailPoster(movie: movie)

                Text(movie.title)
                    .font(.title2.weight(.bold))

                if let date = movie.premiereDisplayShort {
                    Label("Estreia: \(date)", systemImage: "calendar")
                        .font(.subheadline)
                }

                if let rating = movie.contentRating, !rating.isEmpty {
                    Label("Classificação: \(rating)", systemImage: "person.crop.square")
                        .font(.subheadline)
                }

                if let duration = movie.durationDisplay {
                    Label("Duração: \(duration)", systemImage: "clock")
                        .font(.subheadline)
                }

                if !movie.genres.isEmpty {
                    Text(movie.genres.joined(separator: " • "))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                if let synopsis = movie.synopsis, !synopsis.isEmpty {
                    Text(synopsis)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .background(Color(red: 0.07, green: 0.07, blue: 0.07))
        .navigationTitle("Detalhes")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    vm.toggleFavorite(movie)
                } label: {
                    Image(systemName: vm.isFavorite(movie) ? "heart.fill" : "heart")
                        .foregroundStyle(vm.isFavorite(movie) ? .red : .primary)
                }
                .accessibilityIdentifier(ComingSoonAccessibilityID.detailFavoriteButton)

                if let shareURL = movie.shareURL {
                    ShareLink(item: shareURL) {
                        Image(systemName: "square.and.arrow.up")
                    }
                } else {
                    ShareLink(item: movie.title) {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
        }
    }
}
