//
//  ComingSoonViewModel.swift
//  DesafioIngresso
//
//  MVVM: estado da lista “em breve”, alinhado às sugestões do README (busca, refresh, filtros, favoritos, pré-venda).
//  `@Observable` (iOS 17+) expõe mudanças às views sem `ObservableObject`/`@Published`.

import Foundation
import Observation
import OSLog

@Observable
@MainActor
final class ComingSoonViewModel {
    /// Filtros do menu (estreias do mês, favoritos, pré-venda — ver sugestões de produto no README).
    enum ListFilter: String, CaseIterable, Identifiable {
        case all = "Todos"
        case thisMonth = "Este Mês"
        case favorites = "Favoritos"
        case preSale = "Pré-venda"

        var id: String { rawValue }
    }

    enum Phase: Equatable {
        case idle
        case loading
        case loaded
        case failed(String)
    }

    private let service: ComingSoonServiceProtocol
    private let favoritesStore: FavoritesStoring
    private let dateProvider: DateProviding
    private let calendar: Calendar

    /// Busca com debounce curto para não filtrar a cada tecla (campo ligado ao `.searchable`).
    @ObservationIgnored private var searchDebounceTask: Task<Void, Never>?
    @ObservationIgnored private var debouncedSearchText = ""

    private(set) var phase: Phase = .idle
    private(set) var movies: [ComingSoonMovie] = [] {
        didSet { recomputeDerivedData() }
    }
    private(set) var filteredMovies: [ComingSoonMovie] = []
    private(set) var availableGenres: [String] = []
    private(set) var favoriteMovieIDs: Set<String> = []

    var searchText: String = "" {
        didSet { scheduleSearchDebounce() }
    }
    var listFilter: ListFilter = .all {
        didSet { recomputeDerivedData() }
    }
    var selectedGenres: Set<String> = [] {
        didSet { recomputeDerivedData() }
    }

    init(
        service: ComingSoonServiceProtocol = ComingSoonService(),
        favoritesStore: FavoritesStoring = UserDefaultsFavoritesStore(),
        dateProvider: DateProviding = SystemDateProvider(),
        calendar: Calendar = .current
    ) {
        self.service = service
        self.favoritesStore = favoritesStore
        self.dateProvider = dateProvider
        self.calendar = calendar
        self.favoriteMovieIDs = favoritesStore.loadFavoriteIDs()
    }

    func load() async {
        // Guarda se já havia lista antes do await — cancelamento de refresh não deve apagar dados bons.
        let hadMovies = !movies.isEmpty
        phase = .loading
        AppLogger.ui.debug("UI: load started")
        do {
            movies = try await service.fetchMovies()
            phase = .loaded
            AppLogger.ui.info("UI: load success, \(self.movies.count, privacy: .public) movies")
        } catch {
            if isCancellationLikeError(error) {
                restorePhaseAfterCancelledLoad(hadMovies: hadMovies)
            } else {
                let message = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
                phase = .failed(message)
                AppLogger.ui.error("UI: load failed — \(message, privacy: .public)")
            }
        }
    }

    /// Pull-to-refresh e o ciclo de vida do SwiftUI podem cancelar a `Task` da rede; não tratar isso como falha real.
    private func restorePhaseAfterCancelledLoad(hadMovies: Bool) {
        phase = hadMovies ? .loaded : .idle
        AppLogger.ui.debug("UI: load cancelado — estado restaurado")
    }

    private func isCancellationLikeError(_ error: Error) -> Bool {
        if error is CancellationError { return true }
        if let url = error as? URLError, url.code == .cancelled { return true }
        let ns = error as NSError
        return ns.domain == NSURLErrorDomain && ns.code == NSURLErrorCancelled
    }

    private func scheduleSearchDebounce() {
        searchDebounceTask?.cancel()
        let normalized = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        if normalized.isEmpty {
            debouncedSearchText = ""
            recomputeDerivedData()
            return
        }

        searchDebounceTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(250))
            guard !Task.isCancelled else { return }
            await MainActor.run {
                self?.applyDebouncedSearch(normalized)
            }
        }
    }

    private func applyDebouncedSearch(_ value: String) {
        debouncedSearchText = value
        recomputeDerivedData()
    }

    private func recomputeDerivedData() {
        availableGenres = Array(Set(movies.flatMap(\.genres))).sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }

        let baseFiltered = movies.filter { movie in
            let searchMatches: Bool
            if debouncedSearchText.isEmpty {
                searchMatches = true
            } else {
                searchMatches = movie.title.localizedCaseInsensitiveContains(debouncedSearchText)
            }

            let filterMatches: Bool
            let referenceDate = dateProvider.now()
            switch listFilter {
            case .all:
                filterMatches = true
            case .thisMonth:
                guard let premiere = movie.premiereInstant else { return false }
                filterMatches = calendar.isDate(premiere, equalTo: referenceDate, toGranularity: .month)
            case .favorites:
                filterMatches = favoriteMovieIDs.contains(movie.id)
            case .preSale:
                filterMatches = movie.isPreSale
            }

            let genreMatches: Bool
            if selectedGenres.isEmpty {
                genreMatches = true
            } else {
                // Vários chips: o filme precisa conter todos os gêneros escolhidos (AND, não OR).
                genreMatches = selectedGenres.allSatisfy { selected in
                    movie.genres.contains { movieGenre in
                        movieGenre.caseInsensitiveCompare(selected) == .orderedSame
                    }
                }
            }

            return searchMatches && filterMatches && genreMatches
        }

        // Mantém a mesma regra de ordenação do desafio mesmo após filtros locais.
        filteredMovies = ComingSoonSorter.sortedByPremiereDate(baseFiltered)
    }

    func isFavorite(_ movie: ComingSoonMovie) -> Bool {
        favoriteMovieIDs.contains(movie.id)
    }

    func toggleFavorite(_ movie: ComingSoonMovie) {
        if favoriteMovieIDs.contains(movie.id) {
            favoriteMovieIDs.remove(movie.id)
        } else {
            favoriteMovieIDs.insert(movie.id)
        }
        favoritesStore.saveFavoriteIDs(favoriteMovieIDs)
        recomputeDerivedData()
    }

    func toggleGenre(_ genre: String) {
        if let existing = selectedGenres.first(where: { $0.caseInsensitiveCompare(genre) == .orderedSame }) {
            selectedGenres.remove(existing)
        } else {
            selectedGenres.insert(genre)
        }
    }
}
