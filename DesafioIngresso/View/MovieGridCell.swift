//
//  MovieGridCell.swift
//  DesafioIngresso
//
//  Célula da grelha: poster (ou placeholder), título, estreia na faixa, pré-venda e classificação quando existirem.

import Kingfisher
import SwiftUI

struct MovieGridCell: View {
    let movie: ComingSoonMovie
    let isFavorite: Bool
    let onToggleFavorite: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            poster

            HStack(alignment: .top, spacing: 8) {
                Text(movie.title)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, minHeight: 52, maxHeight: 52, alignment: .topLeading)

                Button(action: onToggleFavorite) {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .foregroundStyle(isFavorite ? Color.red : .secondary)
                }
                .buttonStyle(.borderless)
                .contentShape(Rectangle())
                .scaleEffect(isFavorite ? 1.08 : 1.0)
                .animation(.spring(response: 0.25, dampingFraction: 0.65), value: isFavorite)
            }
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }

    private var poster: some View {
        ZStack(alignment: .bottom) {
            posterImage
                .frame(maxWidth: .infinity)
                .aspectRatio(2 / 3, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(alignment: .topTrailing) {
                    // Campo `inPreSale` no JSON (README chama de pré-venda / isPreSale no enunciado).
                    if movie.isPreSale {
                        Text("PRÉ-VENDA")
                            .font(.system(size: 9, weight: .bold))
                            .padding(.horizontal, 5)
                            .padding(.vertical, 3)
                            .background(Color(red: 1.0, green: 0.55, blue: 0.0).opacity(0.95))
                            .foregroundStyle(.black)
                            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                            .padding(.top, 5)
                            .padding(.trailing, 5)
                    }
                }
                .overlay(alignment: .topLeading) {
                    if let rating = movie.contentRating, !rating.isEmpty {
                        Text(ratingDisplayText(for: rating))
                            .font(.caption2.weight(.bold))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 4)
                            .background(ratingColor(for: rating))
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                            .padding(6)
                    }
                }

            if let dateText = movie.premiereDisplayShort {
                Text(dateText)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .frame(maxWidth: .infinity)
                    .background(.black.opacity(0.55))
                    .overlay(
                        Rectangle()
                            .stroke(Color.white.opacity(0.35), lineWidth: 1)
                    )
            }
        }
    }

    @ViewBuilder
    private var posterImage: some View {
        if let url = movie.posterURL {
            KFImage(url)
                .placeholder {
                    PosterPlaceholder()
                }
                .fade(duration: 0.2)
                .resizable()
                .scaledToFill()
        } else {
            PosterPlaceholder()
        }
    }

    /// Cores aproximadas ao padrão brasileiro de selos; o texto vem da API (`contentRating`).
    private func ratingColor(for rating: String) -> Color {
        let normalized = rating.lowercased()
        if normalized.contains("18") { return Color(red: 0.12, green: 0.12, blue: 0.12) }
        if normalized.contains("16") { return Color(red: 0.78, green: 0.10, blue: 0.10) }
        if normalized.contains("14") { return Color(red: 0.95, green: 0.42, blue: 0.07) }
        if normalized.contains("12") { return Color(red: 0.94, green: 0.76, blue: 0.04) }
        if normalized.contains("10") { return Color(red: 0.18, green: 0.46, blue: 0.92) }
        if normalized.contains("livre") { return Color(red: 0.15, green: 0.62, blue: 0.25) }
        return Color.gray
    }

    private func ratingDisplayText(for rating: String) -> String {
        let normalized = rating.lowercased()
        if normalized.contains("verifique") { return "?" }
        if normalized.contains("livre") { return "L" }

        let digits = rating.filter(\.isNumber)
        if !digits.isEmpty { return digits }
        return "?"
    }
}
