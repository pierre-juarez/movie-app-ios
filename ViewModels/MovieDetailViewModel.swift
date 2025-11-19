//
//  MovieDetailViewModel.swift
//  MovieApp
//
//  Created by Pierre Juarez U. on 19/11/25.
//
    
import Foundation
import Combine

@MainActor
class MovieDetailViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var movie: Movie
    @Published var isFavorite = false
    @Published var isLoading = false
    
    // MARK: - Private Properties
    private var cancellables = Set<AnyCancellable>()
    private let favoritesService: FavoritesServiceProtocol
    
    // MARK: - Init
    init(movie: Movie, favoritesService: FavoritesServiceProtocol = FavoritesService.shared) {
        self.movie = movie
        self.favoritesService = favoritesService
        checkIfFavorite()
    }
    
    // MARK: - Public Methods
    func toggleFavorite() {
        if isFavorite {
            favoritesService.removeFavorite(movie)
        } else {
            favoritesService.addFavorite(movie)
        }
        isFavorite.toggle()
    }
    
    // MARK: - Private Methods
    private func checkIfFavorite() {
        isFavorite = favoritesService.isFavorite(movie)
    }
}
