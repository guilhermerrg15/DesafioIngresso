//
//  ComingSoonView.swift
//  DesafioIngresso
//
//  Tela principal do desafio: lista em grelha, loading, pull-to-refresh, busca e filtros (README — sem banner de anúncio).

import SwiftUI

@MainActor
struct ComingSoonView: View {
    @State private var viewModel: ComingSoonViewModel

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(viewModel: ComingSoonViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    init() {
        _viewModel = State(initialValue: ComingSoonViewModel())
    }

    /// Colunas adaptativas: mais colunas em `regular` (ex.: iPad), células mais largas com Dynamic Type acessível.
    private var posterGridColumns: [GridItem] {
        let spacing: CGFloat = 12
        let minimumWidth: CGFloat = {
            if dynamicTypeSize.isAccessibilitySize { return 180 }
            if horizontalSizeClass == .regular { return 96 }
            return 104
        }()
        return [GridItem(.adaptive(minimum: minimumWidth), spacing: spacing, alignment: .top)]
    }

    var body: some View {
        @Bindable var viewModel = viewModel
        NavigationStack {
            ZStack {
                Color(red: 0.07, green: 0.07, blue: 0.07)
                    .ignoresSafeArea()

                content
            }
            .navigationTitle("Filmes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color(red: 0.07, green: 0.07, blue: 0.07), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        ForEach(ComingSoonViewModel.ListFilter.allCases) { filter in
                            Button {
                                viewModel.listFilter = filter
                            } label: {
                                if viewModel.listFilter == filter {
                                    Label(filter.rawValue, systemImage: "checkmark")
                                } else {
                                    Text(filter.rawValue)
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "line.3.horizontal.decrease.circle")
                            Text(viewModel.listFilter.rawValue)
                                .font(.caption.weight(.semibold))
                        }
                    }
                }
            }
            .task {
                // Primeiro load ao montar a hierarquia; não repetir se já saiu de `.idle`.
                if case .idle = viewModel.phase {
                    await viewModel.load()
                }
            }
            .refreshable {
                await viewModel.load()
            }
        }
        .searchable(text: $viewModel.searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Buscar filme")
        .tint(Color(red: 0.29, green: 0.56, blue: 0.89))
    }

    /// Erro em tela cheia; lista com overlay leve quando já há filmes e vem um novo load.
    @ViewBuilder
    private var content: some View {
        if case .failed(let message) = viewModel.phase {
            ErrorStateView(message: message) {
                Task { await viewModel.load() }
            }
        } else if viewModel.movies.isEmpty && (viewModel.phase == .idle || viewModel.phase == .loading) {
            LoadingStateView()
        } else {
            ScrollView {
                VStack(spacing: 8) {
                    GenreFilterBar(
                        availableGenres: viewModel.availableGenres,
                        selectedGenres: viewModel.selectedGenres,
                        onClearAllGenres: { viewModel.selectedGenres.removeAll() },
                        onToggleGenre: { viewModel.toggleGenre($0) }
                    )
                    if viewModel.filteredMovies.isEmpty {
                        EmptyStateView(expandToFill: false)
                            .padding(.top, 16)
                    } else {
                        LazyVGrid(columns: posterGridColumns, spacing: 16) {
                            ForEach(viewModel.filteredMovies) { movie in
                                NavigationLink {
                                    ComingSoonDetailView(viewModel: viewModel, movie: movie)
                                } label: {
                                    MovieGridCell(
                                        movie: movie,
                                        isFavorite: viewModel.isFavorite(movie),
                                        onToggleFavorite: { viewModel.toggleFavorite(movie) }
                                    )
                                    .accessibilityIdentifier(ComingSoonAccessibilityID.movieCell(movie.id))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .accessibilityIdentifier(ComingSoonAccessibilityID.movieGrid)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 16)
                .animation(.easeInOut(duration: 0.2), value: viewModel.filteredMovies.map(\.id))
                .animation(.easeInOut(duration: 0.2), value: viewModel.listFilter)
            }
            .overlay(alignment: .top) {
                if viewModel.phase == .loading, !viewModel.movies.isEmpty {
                    ProgressView()
                        .tint(Color(red: 1.0, green: 0.55, blue: 0.0))
                        .padding(8)
                        .background(.ultraThinMaterial, in: Capsule())
                        .padding(.top, 8)
                }
            }
        }
    }
}

#Preview {
    ComingSoonView()
}
