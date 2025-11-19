//
//  CoordinatorView.swift
//  MovieApp
//
//  Created by Pierre Juarez U. on 19/11/25.
//
    

import SwiftUI

struct CoordinatorView: View {
    @StateObject private var router = AppRouter()
    
    var body: some View {
        NavigationStack(path: $router.navigationPath) {
            MovieListView()
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .movieList:
                        MovieListView()
                    case .movieDetail(let movie):
                        MovieDetailView(movie: movie)
                    case .favorites:
                        FavoritesView()
                    case .search:
                        SearchView()
                    }
                }
        }
        .environmentObject(router)
    }
}

#Preview {
        CoordinatorView()
}
