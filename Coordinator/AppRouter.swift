//
//  AppRouter.swift
//  MovieApp
//
//  Created by Pierre Juarez U. on 19/11/25.
//
    
import SwiftUI

// Definimos todas las rutas
enum Route: Hashable {
    case movieList
    case movieDetail(Movie)
    case favorites
    case search
}

// El coordinator/router maneja la navegación
@MainActor
class AppRouter: ObservableObject {
    @Published var navigationPath = NavigationPath()
    
    // MARK: Navigation methods
    func navigate(to route: Route){
        navigationPath.append(route)
    }
    
    func goBack(){
        guard !navigationPath.isEmpty else {
            return
        }
        navigationPath.removeLast()
    }
    
    func goToRoot(){
        navigationPath = NavigationPath()
    }
    
    func showMovieDetail(_ movie: Movie){
        navigate(to: .movieDetail(movie))
    }
    
    func showFavorites(){
        navigate(to: .favorites)
    }
    
    func showSearch(){
        navigate(to: .search)
    }
}
