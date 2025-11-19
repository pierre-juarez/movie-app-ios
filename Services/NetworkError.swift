//
//  NetworkError.swift
//  MovieApp
//
//  Created by Pierre Juarez U. on 19/11/25.
//
    
import Foundation

enum NetworkError: LocalizedError {
    case invalidURL
    case noData
    case decodingError
    case serverError(Int)
    case unknown(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "URL inválida"
        case .noData:
            return "No se recibieron datos"
        case .decodingError:
            return "Error al procesar los datos"
        case .serverError(let code):
            return "Error del servidor: \(code)"
        case .unknown(let error):
            return error.localizedDescription
        }
    }
}
