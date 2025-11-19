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
        Group {
            if viewModel.favorites.isEmpty {
                emptyState
            } else {
                favoritesList
            }
        }
        .navigationTitle("Favoritos")
    }
    
    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "heart.slash")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No tienes favoritos")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Agrega películas a tus favoritos\npara verlas aquí")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
    
    // MARK: - Favorites List
    private var favoritesList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(viewModel.favorites) { movie in
                    MovieRowView(movie: movie)
                        .onTapGesture {
                            router.showMovieDetail(movie)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                viewModel.removeFavorite(movie)
                            } label: {
                                Label("Eliminar", systemImage: "trash")
                            }
                        }
                }
            }
            .padding()
        }
    }
}

#Preview {
    NavigationStack {
        FavoritesView()
    }
    .environmentObject(AppRouter())
}

