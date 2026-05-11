//
//  GenreFilterBar.swift
//  DesafioIngresso
//
//  Chips horizontais; a lógica de interseção com vários gêneros está no `ComingSoonViewModel`.

import SwiftUI

struct GenreFilterBar: View {
    let availableGenres: [String]
    let selectedGenres: Set<String>
    let onClearAllGenres: () -> Void
    let onToggleGenre: (String) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Button(action: onClearAllGenres) {
                    Text("Todos os gêneros")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(selectedGenres.isEmpty ? Color.orange.opacity(0.25) : Color.white.opacity(0.08))
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)

                ForEach(availableGenres, id: \.self) { genre in
                    Button {
                        onToggleGenre(genre)
                    } label: {
                        Text(genre)
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                selectedGenres.contains(where: { $0.caseInsensitiveCompare(genre) == .orderedSame })
                                    ? Color.orange.opacity(0.25)
                                    : Color.white.opacity(0.08)
                            )
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 2)
        }
    }
}
