//
//  Models.swift
//  MovieBrowser
//
//  Created by Peng Wu on 2025-10-06.
//

import Foundation

struct Movies: Decodable {
    var movies: [Movie]
}

struct Movie: Decodable, Identifiable, Equatable {
    var id: Int
    var name: String
    var thumbnail: String
    var year: Int
    var likes: Bool?
    
    init(id: Int,
         name: String,
         thumbnail: String,
         year: Int,
         likes: Bool? = nil
    ) {
        self.id = id
        self.name = name
        self.thumbnail = thumbnail
        self.year = year
        self.likes = likes
    }
}

struct MovieDetails: Decodable, Equatable {
    var id: Int
    var name: String
    var descripts: String
    var notes: String
    var rating: Float
    var picture: String
    var releaseDate: Date?
    var likes: Bool?
    
    // Formatted for movie ratings on the scale of 10
    lazy var title: String = name + "(\(String(format: "%.1f", rating))/10)"

    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case descripts = "Description"
        case notes = "Notes"
        case rating = "Rating"
        case picture
        case releaseDate
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(Int.self, forKey: .id)
        self.name = try container.decode(String.self, forKey: .name)
        self.descripts = try container.decode(String.self, forKey: .descripts)
        self.notes = try container.decode(String.self, forKey: .notes)
        self.rating = try container.decode(Float.self, forKey: .rating)
        self.picture = try container.decode(String.self, forKey: .picture)
        if let dateInterval = try container.decodeIfPresent(Double.self, forKey: .releaseDate) {
            self.releaseDate = Date(timeIntervalSince1970: dateInterval)
        }
    }
    
    init(id: Int,
         name: String,
         descripts: String,
         notes: String,
         rating: Float,
         picture: String,
         releaseDate: Date? = nil,
         likes: Bool? = nil
    ) {
        self.id = id
        self.name = name
        self.descripts = descripts
        self.notes = notes
        self.rating = rating
        self.picture = picture
        self.releaseDate = releaseDate
        self.likes = likes
    }
}
