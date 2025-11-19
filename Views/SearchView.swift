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
        ZStack {
            // Background
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            if viewModel.searchText.isEmpty {
                // Initial state
                initialState
            } else if viewModel.isLoading {
                // Loading
                loadingState
            } else if viewModel.movies.isEmpty {
                // No results
                emptyResultsState
            } else {
                // Results
                searchResults
            }
        }
        .navigationTitle("Buscar")
        .searchable(
            text: $viewModel.searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Escribe el nombre de la película..."
        )
    }
    
    // MARK: - Initial State
    private var initialState: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.1))
                    .frame(width: 100, height: 100)
                
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 40))
                    .foregroundStyle(.blue)
            }
            
            VStack(spacing: 8) {
                Text("Buscar películas")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Escribe en el buscador para encontrar\nla película que buscas")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(40)
    }
    
    // MARK: - Loading State
    private var loadingState: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.3)
                .tint(.blue)
            
            Text("Buscando...")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
    
    // MARK: - Empty Results State
    private var emptyResultsState: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(Color.gray.opacity(0.1))
                    .frame(width: 100, height: 100)
                
                Image(systemName: "film.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(.gray)
            }
            
            VStack(spacing: 8) {
                Text("Sin resultados")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("No encontramos películas con\n\"\(viewModel.searchText)\"")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Button {
                viewModel.searchText = ""
            } label: {
                Label("Limpiar búsqueda", systemImage: "xmark.circle")
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .buttonStyle(.bordered)
            .tint(.blue)
        }
        .padding(40)
    }
    
    // MARK: - Search Results
    private var searchResults: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                // Results count
                HStack {
                    Text("\(viewModel.movies.count) resultado\(viewModel.movies.count == 1 ? "" : "s")")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    Spacer()
                }
                .padding(.horizontal, 4)
                
                ForEach(viewModel.movies) { movie in
                    MovieRowView(movie: movie)
                        .onTapGesture {
                            router.showMovieDetail(movie)
                        }
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
            .padding(.bottom, 20)
        }
        .scrollIndicators(.hidden)
    }
}

// MARK: - SearchViewModel
@MainActor
class SearchViewModel: ObservableObject {
    @Published var movies: [Movie] = []
    @Published var searchText = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    private let movieService: MovieServiceProtocol
    
    init(movieService: MovieServiceProtocol = MovieService()) {
        self.movieService = movieService
        setupSearchBinding()
    }
    
    private func setupSearchBinding() {
        // Search when text changes (with debounce)
        $searchText
            .debounce(for: .milliseconds(500), scheduler: DispatchQueue.main)
            .removeDuplicates()
            .filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
            .sink { [weak self] query in
                self?.searchMovies(query: query)
            }
            .store(in: &cancellables)
        
        // Clear results when search is empty
        $searchText
            .filter { $0.isEmpty }
            .sink { [weak self] _ in
                self?.movies = []
                self?.errorMessage = nil
            }
            .store(in: &cancellables)
    }
    
    private func searchMovies(query: String) {
        isLoading = true
        errorMessage = nil
        
        movieService.searchMovies(query: query)
            .sink { [weak self] completion in
                self?.isLoading = false
                
                if case .failure(let error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] movies in
                self?.movies = movies
            }
            .store(in: &cancellables)
    }
}

#Preview {
    NavigationStack {
        SearchView()
    }
    .environmentObject(AppRouter())
}
