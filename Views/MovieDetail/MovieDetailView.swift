//
//  MovieDetailView.swift
//  MovieApp
//
//  Created by Pierre Juarez U. on 19/11/25.
//
    
import SwiftUI

struct MovieDetailView: View {
    @StateObject private var viewModel: MovieDetailViewModel
    @EnvironmentObject private var router: AppRouter
    
    init(movie: Movie) {
        _viewModel = StateObject(wrappedValue: MovieDetailViewModel(movie: movie))
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Backdrop Image
                backdropSection
                
                // Content
                VStack(alignment: .leading, spacing: 16) {
                    // Title and Rating
                    headerSection
                    
                    Divider()
                    
                    // Overview
                    overviewSection
                }
                .padding()
            }
        }
        .navigationTitle(viewModel.movie.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    viewModel.toggleFavorite()
                } label: {
                    Image(systemName: viewModel.isFavorite ? "heart.fill" : "heart")
                        .foregroundColor(viewModel.isFavorite ? .red : .gray)
                }
            }
        }
    }
    
    // MARK: - Backdrop Section
    private var backdropSection: some View {
        AsyncImage(url: viewModel.movie.backdropURL ?? viewModel.movie.posterURL) { phase in
            switch phase {
            case .empty:
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .overlay {
                        ProgressView()
                    }
            case .success(let image):
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            case .failure:
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .overlay {
                        Image(systemName: "photo")
                            .font(.largeTitle)
                            .foregroundColor(.gray)
                    }
            @unknown default:
                EmptyView()
            }
        }
        .frame(height: 250)
        .clipped()
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(viewModel.movie.title)
                .font(.title)
                .fontWeight(.bold)
            
            HStack(spacing: 16) {
                // Year
                Label(viewModel.movie.year, systemImage: "calendar")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                // Rating
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                    Text(viewModel.movie.formattedRating)
                        .fontWeight(.semibold)
                }
                .font(.subheadline)
            }
        }
    }
    
    // MARK: - Overview Section
    private var overviewSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Sinopsis")
                .font(.headline)
            
            Text(viewModel.movie.overview)
                .font(.body)
                .foregroundColor(.secondary)
                .lineSpacing(4)
        }
    }
}

#Preview {
    NavigationStack {
        MovieDetailView(movie: Movie(
            id: 1,
            title: "Película de Ejemplo",
            overview: "Esta es una descripción de ejemplo para la película que estamos mostrando. Es una historia emocionante llena de aventuras.",
            posterPath: nil,
            backdropPath: nil,
            voteAverage: 8.5,
            releaseDate: "2024-01-15",
            genreIds: [28, 12]
        ))
    }
    .environmentObject(AppRouter())
}
