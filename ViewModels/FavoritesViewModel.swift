//
//  FavoritesViewModel.swift
//  MovieApp
//
//  Created by Pierre Juarez U. on 19/11/25.
//
    
import Foundation
import Combine

@MainActor
class FavoritesViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var favorites: [Movie] = []
    
    // MARK: - Private Properties
    private var cancellables = Set<AnyCancellable>()
    private let favoritesService: FavoritesServiceProtocol
    
    // MARK: - Init
    init(favoritesService: FavoritesServiceProtocol = FavoritesService.shared) {
        self.favoritesService = favoritesService
        loadFavorites()
        observeFavorites()
    }
    
    // MARK: - Private Methods
    private func loadFavorites() {
        favorites = favoritesService.getFavorites()
    }
    
    private func observeFavorites() {
        favoritesService.favoritesPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] movies in
                self?.favorites = movies
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Public Methods
    func removeFavorite(_ movie: Movie) {
        favoritesService.removeFavorite(movie)
    }
}
