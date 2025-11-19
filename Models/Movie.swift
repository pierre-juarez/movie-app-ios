//
//  Movie.swift
//  MovieApp
//
//  Created by Pierre Juarez U. on 19/11/25.
//
    
import Foundation

struct Movie: Identifiable, Codable, Hashable {
    let id: Int
    let title: String
    let overview: String
    let posterPath: String?
    let backdropPath: String?
    let voteAverage: Double
    let releaseDate: String?
    let genreIds: [Int]?
    
    enum CodingKeys: String, CodingKey {
        case id, title, overview
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case voteAverage = "vote_average"
        case releaseDate = "release_date"
        case genreIds = "genre_ids"
    }
    
    // Computed properties útiles
    var posterURL: URL? {
        guard let posterPath = posterPath else { return nil }
        return URL(string: Constants.API.imageBaseURL + posterPath)
    }
    
    var backdropURL: URL? {
        guard let backdropPath = backdropPath else { return nil }
        return URL(string: Constants.API.imageBaseURL + backdropPath)
    }
    
    var formattedRating: String {
        String(format: "%.1f", voteAverage)
    }
    
    var year: String {
        guard let releaseDate = releaseDate, releaseDate.count >= 4 else {
            return "N/A"
        }
        return String(releaseDate.prefix(4))
    }
}
