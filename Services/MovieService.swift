//
//  MovieService.swift
//  MovieApp
//
//  Created by Pierre Juarez U. on 19/11/25.
//
    
import Foundation
import Combine

protocol MovieServiceProtocol {
    func fetchPopularMovies() -> AnyPublisher<[Movie], NetworkError>
    func searchMovies(query: String) -> AnyPublisher<[Movie], NetworkError>
    func fetchMovieDetail(id: Int) -> AnyPublisher<Movie, NetworkError>
}

class MovieService: MovieServiceProtocol {
    
    private let session: URLSession
    
    init(session: URLSession = .shared) {
        self.session = session
    }
    
    // MARK: - Fetch Popular Movies
    func fetchPopularMovies() -> AnyPublisher<[Movie], NetworkError> {
        let urlString = "\(Constants.API.baseURL)/movie/popular"
        
        guard let url = URL(string: urlString) else {
            return Fail(error: NetworkError.invalidURL)
                .eraseToAnyPublisher()
        }
        
        return session.dataTaskPublisher(for: url)
            .tryMap { data, response in
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw NetworkError.noData
                }
                
                guard (200...299).contains(httpResponse.statusCode) else {
                    throw NetworkError.serverError(httpResponse.statusCode)
                }
                
                return data
            }
            .decode(type: MovieResponse.self, decoder: JSONDecoder())
            .map(\.results)
            .mapError { error in
                if let networkError = error as? NetworkError {
                    return networkError
                } else if error is DecodingError {
                    return NetworkError.decodingError
                } else {
                    return NetworkError.unknown(error)
                }
            }
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    // MARK: - Search Movies
    func searchMovies(query: String) -> AnyPublisher<[Movie], NetworkError> {
        let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        let urlString = "\(Constants.API.baseURL)/search/movie?api_key=\(Constants.API.apiKey)&language=es-ES&query=\(encodedQuery)"
        
        guard let url = URL(string: urlString) else {
            return Fail(error: NetworkError.invalidURL)
                .eraseToAnyPublisher()
        }
        
        return session.dataTaskPublisher(for: url)
            .tryMap { data, response in
                guard let httpResponse = response as? HTTPURLResponse,
                      (200...299).contains(httpResponse.statusCode) else {
                    throw NetworkError.serverError((response as? HTTPURLResponse)?.statusCode ?? 0)
                }
                return data
            }
            .decode(type: MovieResponse.self, decoder: JSONDecoder())
            .map(\.results)
            .mapError { error in
                if let networkError = error as? NetworkError {
                    return networkError
                } else if error is DecodingError {
                    return NetworkError.decodingError
                } else {
                    return NetworkError.unknown(error)
                }
            }
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    // MARK: - Fetch Movie Detail
    func fetchMovieDetail(id: Int) -> AnyPublisher<Movie, NetworkError> {
        let urlString = "\(Constants.API.baseURL)/movie/\(id)?api_key=\(Constants.API.apiKey)&language=es-ES"
        
        guard let url = URL(string: urlString) else {
            return Fail(error: NetworkError.invalidURL)
                .eraseToAnyPublisher()
        }
        
        return session.dataTaskPublisher(for: url)
            .tryMap { data, response in
                guard let httpResponse = response as? HTTPURLResponse,
                      (200...299).contains(httpResponse.statusCode) else {
                    throw NetworkError.serverError((response as? HTTPURLResponse)?.statusCode ?? 0)
                }
                return data
            }
            .decode(type: Movie.self, decoder: JSONDecoder())
            .mapError { error in
                if let networkError = error as? NetworkError {
                    return networkError
                } else if error is DecodingError {
                    return NetworkError.decodingError
                } else {
                    return NetworkError.unknown(error)
                }
            }
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
}
