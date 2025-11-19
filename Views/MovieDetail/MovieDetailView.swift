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
                // Hero Image with Gradient
                heroSection
                
                // Content
                VStack(alignment: .leading, spacing: 24) {
                    // Title and Quick Info
                    headerSection
                    
                    // Stats Row
                    statsRow
                    
                    // Overview
                    overviewSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 40)
            }
        }
        .ignoresSafeArea(edges: .top)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                favoriteButton
            }
        }
    }
    
    // MARK: - Hero Section
    private var heroSection: some View {
        ZStack(alignment: .bottom) {
            // Backdrop Image
            AsyncImage(url: viewModel.movie.backdropURL ?? viewModel.movie.posterURL) { phase in
                switch phase {
                case .empty:
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .overlay {
                            ProgressView()
                                .tint(.white)
                        }
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                case .failure:
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [.gray.opacity(0.5), .gray.opacity(0.3)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .overlay {
                            Image(systemName: "film")
                                .font(.system(size: 50))
                                .foregroundStyle(.white.opacity(0.5))
                        }
                @unknown default:
                    EmptyView()
                }
            }
            .frame(height: 300)
            .clipped()
            
            // Gradient Overlay
            LinearGradient(
                colors: [
                    .clear,
                    .clear,
                    Color(.systemBackground).opacity(0.8),
                    Color(.systemBackground)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 300)
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(viewModel.movie.title)
                .font(.title)
                .fontWeight(.bold)
                .foregroundStyle(.primary)
            
            HStack(spacing: 8) {
                // Year Badge
                Text(viewModel.movie.year)
                    .font(.caption)
                    .fontWeight(.medium)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.blue.opacity(0.15))
                    .foregroundStyle(.blue)
                    .clipShape(Capsule())
                
                // Rating Badge
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.caption2)
                    Text(viewModel.movie.formattedRating)
                        .fontWeight(.semibold)
                }
                .font(.caption)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.yellow.opacity(0.15))
                .foregroundStyle(.orange)
                .clipShape(Capsule())
            }
        }
    }
    
    // MARK: - Stats Row
    private var statsRow: some View {
        HStack(spacing: 0) {
            statItem(
                icon: "calendar",
                title: "Año",
                value: viewModel.movie.year
            )
            
            Divider()
                .frame(height: 40)
            
            statItem(
                icon: "star.fill",
                title: "Rating",
                value: viewModel.movie.formattedRating
            )
            
            Divider()
                .frame(height: 40)
            
            statItem(
                icon: "film",
                title: "Tipo",
                value: "Película"
            )
        }
        .padding(.vertical, 16)
        .background {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
        }
    }
    
    private func statItem(icon: String, title: String, value: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.blue)
            
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Overview Section
    private var overviewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "text.alignleft")
                    .foregroundStyle(.blue)
                Text("Sinopsis")
                    .fontWeight(.semibold)
            }
            .font(.headline)
            
            Text(viewModel.movie.overview.isEmpty ? "Sin descripción disponible." : viewModel.movie.overview)
                .font(.body)
                .foregroundStyle(.secondary)
                .lineSpacing(6)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
        }
    }
    
    // MARK: - Favorite Button
    private var favoriteButton: some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                viewModel.toggleFavorite()
            }
        } label: {
            Image(systemName: viewModel.isFavorite ? "heart.fill" : "heart")
                .font(.title3)
                .foregroundStyle(viewModel.isFavorite ? .red : .gray)
                .scaleEffect(viewModel.isFavorite ? 1.1 : 1.0)
        }
    }
}

#Preview {
    NavigationStack {
        MovieDetailView(movie: Movie(
            id: 1,
            title: "Dune: Part Two",
            overview: "Sigue el viaje mítico de Paul Atreides mientras se une a Chani y los Fremen en una guerra de venganza contra los conspiradores que destruyeron a su familia. Al enfrentarse a una elección entre el amor de su vida y el destino del universo conocido, Paul se esfuerza por evitar un futuro terrible que solo él puede prever.",
            posterPath: nil,
            backdropPath: nil,
            voteAverage: 8.5,
            releaseDate: "2024-02-27",
            genreIds: [878, 12]
        ))
    }
    .environmentObject(AppRouter())
}
