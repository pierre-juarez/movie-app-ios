//
//  FavoritesView.swift
//  MovieApp
//
//  Created by Pierre Juarez U. on 19/11/25.
//

import SwiftUI

struct FavoritesView: View {
    @StateObject private var viewModel = FavoritesViewModel()
    @EnvironmentObject private var router: AppRouter
    
    var body: some View {
        ZStack {
            // Background
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            if viewModel.favorites.isEmpty {
                emptyState
            } else {
                favoritesList
            }
        }
        .navigationTitle("Favoritos")
        .navigationBarTitleDisplayMode(.large)
    }
    
    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: 20) {
            // Icon with background
            ZStack {
                Circle()
                    .fill(Color.red.opacity(0.1))
                    .frame(width: 100, height: 100)
                
                Image(systemName: "heart.slash")
                    .font(.system(size: 40))
                    .foregroundStyle(.red.opacity(0.6))
            }
            
            VStack(spacing: 8) {
                Text("No tienes favoritos")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Las películas que marques como favoritas\naparecerán aquí")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Button {
                router.goBack()
            } label: {
                Label("Explorar películas", systemImage: "film")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .tint(.blue)
            .padding(.top, 8)
        }
        .padding(40)
    }
    
    // MARK: - Favorites List
    private var favoritesList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                // Header info
                HStack {
                    Text("\(viewModel.favorites.count) película\(viewModel.favorites.count == 1 ? "" : "s")")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    Spacer()
                }
                .padding(.horizontal, 4)
                
                ForEach(viewModel.favorites) { movie in
                    FavoriteRowView(
                        movie: movie,
                        onTap: {
                            router.showMovieDetail(movie)
                        },
                        onDelete: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                viewModel.removeFavorite(movie)
                            }
                        }
                    )
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
            .padding(.bottom, 20)
        }
        .scrollIndicators(.hidden)
    }
}

// MARK: - Favorite Row View
struct FavoriteRowView: View {
    let movie: Movie
    let onTap: () -> Void
    let onDelete: () -> Void
    
    @State private var offset: CGFloat = 0
    @State private var showDeleteButton = false
    
    var body: some View {
        ZStack(alignment: .trailing) {
            // Delete button background
            if showDeleteButton {
                Button(action: onDelete) {
                    Image(systemName: "trash.fill")
                        .font(.title3)
                        .foregroundStyle(.white)
                        .frame(width: 80, height: 125)
                        .background(Color.red)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .transition(.move(edge: .trailing).combined(with: .opacity))
            }
            
            // Main content
            HStack(spacing: 14) {
                // Poster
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
                
                // Info
                VStack(alignment: .leading, spacing: 6) {
                    Text(movie.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .lineLimit(2)
                    
                    HStack(spacing: 12) {
                        Label(movie.year, systemImage: "calendar")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                .foregroundStyle(.yellow)
                            Text(movie.formattedRating)
                                .fontWeight(.semibold)
                        }
                        .font(.caption)
                    }
                    
                    // Favorite indicator
                    HStack(spacing: 4) {
                        Image(systemName: "heart.fill")
                            .foregroundStyle(.red)
                        Text("En favoritos")
                    }
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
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
            .offset(x: offset)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        if value.translation.width < 0 {
                            offset = value.translation.width
                        }
                    }
                    .onEnded { value in
                        withAnimation(.spring(response: 0.3)) {
                            if value.translation.width < -80 {
                                offset = -90
                                showDeleteButton = true
                            } else {
                                offset = 0
                                showDeleteButton = false
                            }
                        }
                    }
            )
            .onTapGesture {
                if showDeleteButton {
                    withAnimation(.spring(response: 0.3)) {
                        offset = 0
                        showDeleteButton = false
                    }
                } else {
                    onTap()
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        FavoritesView()
    }
    .environmentObject(AppRouter())
}
