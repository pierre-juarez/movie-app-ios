//
//  MovieListViewModel.swift
//  MovieApp
//
//  Created by Pierre Juarez U. on 19/11/25.
//

import Foundation
import Combine

@MainActor
class MovieListViewModel: ObservableObject {
    // MARK: - Published Properties (Outputs)
    @Published var movies: [Movie] = []
    @Published var filteredMovies: [Movie] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var searchText: String = ""
    
    // MARK: - Private Properties
    
    private var cancellables = Set<AnyCancellable>()
    private let movieService: MovieServiceProtocol
    
    // MARK: Init
    
    init(movieService: MovieServiceProtocol = MovieService()) {
        self.movieService = movieService
        setupSearchBinding()
    }
    
    // MARK: - Setup
    private func setupSearchBinding(){
        // Observar cambios en searchText con debounce
        $searchText
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .removeDuplicates()
            .sink{ [weak self] query in
                self?.filterMovies(query: query)
            }
            .store(in: &cancellables)
        
    }
    
    // MARK: - Public methods
    func loadMovies() {
        isLoading = true
        
        movieService.fetchPopularMovies()
            .sink{ [weak self] completion in
                self?.isLoading = false
                
                if case .failure(let error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] movies in
                self?.movies = movies
                self?.filteredMovies = movies
            }
            .store(in: &cancellables)
    }
    
    func refreshMovies() async{
        loadMovies()
    }
    
    // MARK: - Private Methods
    private func filterMovies(query: String) {
        if query.isEmpty {
            filteredMovies = movies
        } else {
            filteredMovies = movies.filter{ movie in
                movie.title.localizedCaseInsensitiveContains(query)
            }
        }
    }
}
