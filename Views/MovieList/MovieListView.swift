//
//  MovieListView.swift
//  MovieApp
//
//  Created by Pierre Juarez U. on 19/11/25.
//
    
import SwiftUI

struct MovieListView: View {
    @StateObject private var viewModel = MovieListViewModel()
    @EnvironmentObject private var router: AppRouter
    
    
    var body: some View {
        ZStack {
            if viewModel.isLoading && viewModel.movies.isEmpty {
                ProgressView("Cargando peliculas...")
                    .scaleEffect(1.2)
            } else if let error = viewModel.errorMessage {
                ErrorView(message: error){
                    viewModel.loadMovies()
                }
            } else {
                movieList
            }
        }
        .navigationTitle("PeliApps")
        .searchable(text: $viewModel.searchText, prompt: "Buscar película...")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    router.showFavorites()
                }) {
                    Image(systemName: "heart.fill")
                        .foregroundColor(.red)
                }
            }
        }
        .onAppear {
            if viewModel.movies.isEmpty {
                viewModel.loadMovies()
            }
        }
        .refreshable {
            await viewModel.refreshMovies()
        }
    }
    
    // MARK: - Movie List
    private var movieList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(viewModel.filteredMovies){ movie in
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

#Preview {
    NavigationStack {
        MovieListView()
    }
    .environmentObject(AppRouter())
}
