//
//  SearchView.swift
//  MovieApp
//
//  Created by Pierre Juarez U. on 19/11/25.
//
    
import SwiftUI
import Combine

struct SearchView: View {
    @StateObject private var viewModel = SearchViewModel()
    @EnvironmentObject private var router: AppRouter
    
    var body: some View {
        VStack{
            if viewModel.isLoading {
                ProgressView()
            } else if viewModel.movies.isEmpty && !viewModel.searchText.isEmpty {
                Text("No se encontraron resultados")
                    .foregroundColor(.secondary)
            } else {
                ScrollView {
                    LazyVStack {
                        ForEach(viewModel.movies){ movie in
                            MovieRowView(movie: movie)
                                .onTapGesture {
                                    router.showMovieDetail(movie)
                                }
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationTitle("Buscar")
        .searchable(text: $viewModel.searchText, prompt: "Buscar película...")
    }
}

// MARK: - SearchViewModel
@MainActor
class SearchViewModel: ObservableObject {
    @Published var movies: [Movie] = []
    @Published var searchText = ""
    @Published var isLoading = false
    
    private var cancellables = Set<AnyCancellable>()
    private let movieService: MovieServiceProtocol
    
    init(movieService: MovieServiceProtocol = MovieService()) {
        self.movieService = movieService
        setupSearchBinding()
    }
    
    private func setupSearchBinding() {
        $searchText
            .debounce(for: .milliseconds(500), scheduler: DispatchQueue.main)
            .removeDuplicates()
            .filter { !$0.isEmpty }
            .sink { [weak self] query in
                self?.searchMovies(query: query)
            }
            .store(in: &cancellables)
        
        // Clear results when search is empty
        $searchText
            .filter { $0.isEmpty }
            .sink { [weak self] _ in
                self?.movies = []
            }
            .store(in: &cancellables)
    }
    
    private func searchMovies(query: String) {
        isLoading = true
        
        movieService.searchMovies(query: query)
            .sink { [weak self] completion in
                self?.isLoading = false
            } receiveValue: { [weak self] movies in
                self?.movies = movies
            }
            .store(in: &cancellables)
    }
}
