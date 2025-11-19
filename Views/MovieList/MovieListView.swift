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
            // Background
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            if viewModel.isLoading && viewModel.movies.isEmpty {
                loadingView
            } else if let error = viewModel.errorMessage {
                ErrorView(message: error) {
                    viewModel.loadMovies()
                }
            } else if viewModel.filteredMovies.isEmpty && !viewModel.searchText.isEmpty {
                emptySearchView
            } else if viewModel.movies.isEmpty {
                emptyMoviesView
            } else {
                movieList
            }
        }
        .navigationTitle("MovieApp🎬")
        .navigationBarTitleDisplayMode(.large)
        .searchable(
            text: $viewModel.searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Buscar película..."
        )
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    router.showFavorites()
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color.red.opacity(0.15))
                            .frame(width: 36, height: 36)
                        
                        Image(systemName: "heart.fill")
                            .foregroundStyle(.red)
                            .font(.subheadline)
                    }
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
    
    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.1))
                    .frame(width: 80, height: 80)
                
                ProgressView()
                    .scaleEffect(1.5)
                    .tint(.blue)
            }
            
            Text("Cargando películas...")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
    
    // MARK: - Empty Search View
    private var emptySearchView: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(Color.orange.opacity(0.1))
                    .frame(width: 100, height: 100)
                
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 40))
                    .foregroundStyle(.orange)
            }
            
            VStack(spacing: 8) {
                Text("Sin resultados")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("No encontramos películas con \"\(viewModel.searchText)\"")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Button {
                viewModel.searchText = ""
            } label: {
                Label("Limpiar búsqueda", systemImage: "xmark.circle")
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .buttonStyle(.borderedProminent)
            .tint(.orange)
        }
        .padding()
    }
    
    // MARK: - Empty Movies View
    private var emptyMoviesView: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(Color.purple.opacity(0.1))
                    .frame(width: 100, height: 100)
                
                Image(systemName: "film")
                    .font(.system(size: 40))
                    .foregroundStyle(.purple)
            }
            
            VStack(spacing: 8) {
                Text("No hay películas")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Intenta recargar la página")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            Button {
                viewModel.loadMovies()
            } label: {
                Label("Recargar", systemImage: "arrow.clockwise")
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .buttonStyle(.borderedProminent)
            .tint(.purple)
        }
        .padding()
    }
    
    // MARK: - Movie List
    private var movieList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                // Results count with accent
                if !viewModel.searchText.isEmpty {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        
                        Text("\(viewModel.filteredMovies.count) resultado\(viewModel.filteredMovies.count == 1 ? "" : "s")")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        
                        Spacer()
                    }
                    .padding(.horizontal, 4)
                }
                
                ForEach(viewModel.filteredMovies) { movie in
                    MovieCardView(movie: movie)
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

// MARK: - Movie Card View (Colorful version)
struct MovieCardView: View {
    let movie: Movie
    
    // Color based on rating
    private var ratingColor: Color {
        if movie.voteAverage >= 8 {
            return .green
        } else if movie.voteAverage >= 6 {
            return .yellow
        } else if movie.voteAverage >= 4 {
            return .orange
        } else {
            return .red
        }
    }
    
    var body: some View {
        HStack(spacing: 14) {
            // Poster with colored border based on rating
            ZStack(alignment: .topLeading) {
                AsyncImage(url: movie.posterURL) { phase in
                    switch phase {
                    case .empty:
                        RoundedRectangle(cornerRadius: 12)
                            .fill(
                                LinearGradient(
                                    colors: [.blue.opacity(0.3), .purple.opacity(0.3)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .overlay {
                                ProgressView()
                                    .tint(.white)
                            }
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    case .failure:
                        RoundedRectangle(cornerRadius: 12)
                            .fill(
                                LinearGradient(
                                    colors: [.gray.opacity(0.3), .gray.opacity(0.2)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .overlay {
                                Image(systemName: "photo")
                                    .font(.title2)
                                    .foregroundStyle(.gray)
                            }
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(width: 90, height: 130)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                // Rating badge on poster
                HStack(spacing: 2) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 8))
                    Text(movie.formattedRating)
                        .font(.system(size: 10, weight: .bold))
                }
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(ratingColor)
                .foregroundStyle(.white)
                .clipShape(Capsule())
                .offset(x: 4, y: 4)
            }
            
            // Info
            VStack(alignment: .leading, spacing: 8) {
                // Title
                Text(movie.title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .lineLimit(2)
                    .foregroundStyle(.primary)
                
                // Year badge
                HStack(spacing: 8) {
                    // Year
                    HStack(spacing: 4) {
                        Image(systemName: "calendar")
                            .font(.system(size: 10))
                        Text(movie.year)
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blue.opacity(0.1))
                    .foregroundStyle(.blue)
                    .clipShape(Capsule())
                }
                
                // Overview
                Text(movie.overview)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .padding(.top, 2)
            }
            
            Spacer(minLength: 0)
            
            // Chevron with color
            Image(systemName: "chevron.right.circle.fill")
                .font(.title3)
                .foregroundStyle(.blue.opacity(0.3))
        }
        .padding(12)
        .background {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 4)
        }
        .contentShape(Rectangle())
    }
}

#Preview {
    NavigationStack {
        MovieListView()
    }
    .environmentObject(AppRouter())
}
