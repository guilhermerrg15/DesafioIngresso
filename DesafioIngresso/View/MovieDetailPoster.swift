//
//  MovieDetailPoster.swift
//  DesafioIngresso
//
//  Poster maior no detalhe; mesma pipeline Kingfisher que na célula (URLs `.webp` da CDN).

import Kingfisher
import SwiftUI

struct MovieDetailPoster: View {
    let movie: ComingSoonMovie

    var body: some View {
        Group {
            if let url = movie.posterURL {
                KFImage(url)
                    .placeholder { PosterPlaceholder() }
                    .fade(duration: 0.2)
                    .resizable()
                    .scaledToFill()
            } else {
                PosterPlaceholder()
            }
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(2 / 3, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
