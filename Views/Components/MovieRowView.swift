//
//  MovieRowView.swift
//  MovieApp
//
//  Created by Pierre Juarez U. on 19/11/25.
//
    
import SwiftUI

struct MovieRowView: View {
    let movie: Movie
    
    var body: some View {
        HStack(spacing: 14) {
            // Poster
            posterImage
            
            // Info
            VStack(alignment: .leading, spacing: 6) {
                // Title
                Text(movie.title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .lineLimit(2)
                    .foregroundStyle(.primary)
                
                // Year and Rating
                HStack(spacing: 12) {
                    // Year
                    Label(movie.year, systemImage: "calendar")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    // Rating
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .foregroundStyle(.yellow)
                        Text(movie.formattedRating)
                            .fontWeight(.semibold)
                    }
                    .font(.caption)
                }
                
                // Overview
                Text(movie.overview)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .padding(.top, 2)
            }
            
            Spacer(minLength: 0)
            
            // Chevron
            Image(systemName: "chevron.right")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.tertiary)
        }
        .padding(12)
        .background {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 4)
        }
        .contentShape(Rectangle())
    }
    
    // MARK: - Poster Image
    private var posterImage: some View {
        AsyncImage(url: movie.posterURL) { phase in
            switch phase {
            case .empty:
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.gray.opacity(0.2))
                    .overlay {
                        ProgressView()
                            .tint(.gray)
                    }
            case .success(let image):
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .transition(.opacity)
            case .failure:
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.gray.opacity(0.2))
                    .overlay {
                        Image(systemName: "photo")
                            .font(.title2)
                            .foregroundStyle(.gray)
                    }
            @unknown default:
                EmptyView()
            }
        }
        .frame(width: 85, height: 125)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

#Preview {
    VStack {
        MovieRowView(movie: Movie(
            id: 1,
            title: "Película de Ejemplo con Título Largo",
            overview: "Esta es una descripción de ejemplo para la película que estamos mostrando en la interfaz de usuario.",
            posterPath: nil,
            backdropPath: nil,
            voteAverage: 8.5,
            releaseDate: "2024-01-15",
            genreIds: [28, 12]
        ))
        
        MovieRowView(movie: Movie(
            id: 2,
            title: "Otra Película",
            overview: "Descripción corta.",
            posterPath: nil,
            backdropPath: nil,
            voteAverage: 7.2,
            releaseDate: "2023-06-20",
            genreIds: [35]
        ))
    }
    .padding()
    .background(Color(.systemGray6))
}
