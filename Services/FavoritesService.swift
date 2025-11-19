//
//  FavoritesService.swift
//  MovieApp
//
//  Created by Pierre Juarez U. on 19/11/25.
//
    
import Foundation
import Combine

protocol FavoritesServiceProtocol {
    var favoritesPublisher: AnyPublisher<[Movie], Never> { get }
    func getFavorites() -> [Movie]
    func addFavorite(_ movie: Movie)
    func removeFavorite(_ movie: Movie)
    func isFavorite(_ movie: Movie) -> Bool
}

class FavoritesService: FavoritesServiceProtocol {
    static let shared = FavoritesService()
    
    // MARK: - Private Properties
    private let favoritesSubject = CurrentValueSubject<[Movie], Never>([])
    private let userDefaultsKey = "favorite_movies"
    
    // MARK: - Public Properties
    var favoritesPublisher: AnyPublisher<[Movie], Never> {
        favoritesSubject.eraseToAnyPublisher()
    }
    
    // MARK: - Init
    private init(){
        loadFromUserDefaults()
    }
    
    // MARK: - Public Methods
    func getFavorites() -> [Movie] {
        favoritesSubject.value
    }
    
    func addFavorite(_ movie: Movie) {
        var favorites = favoritesSubject.value
        guard !favorites.contains(where: { $0.id == movie.id }) else { return }
        favorites.append(movie)
        favoritesSubject.send(favorites)
        saveToUserDefaults()
    }
    
    func removeFavorite(_ movie: Movie) {
        var favorites = favoritesSubject.value
        favorites.removeAll(where: { $0.id == movie.id })
        favoritesSubject.send(favorites)
        saveToUserDefaults()
    }
    
    func isFavorite(_ movie: Movie) -> Bool {
        favoritesSubject.value.contains(where: { $0.id == movie.id })
    }
    
    // MARK: Private Methods
    private func saveToUserDefaults() {
        if let encoded = try? JSONEncoder().encode(favoritesSubject.value) {
            UserDefaults.standard.set(encoded, forKey: userDefaultsKey)
        }
    }
    
    private func loadFromUserDefaults() {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey),
              let favorites = try? JSONDecoder().decode([Movie].self, from: data) else { return }
        favoritesSubject.send(favorites)
    }
}
