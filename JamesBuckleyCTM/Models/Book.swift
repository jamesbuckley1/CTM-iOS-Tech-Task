//
//  Book.swift
//  JamesBuckleyCTM
//
//  Created by James Buckley on 01/03/2026.
//

import Foundation

struct Book: Codable, Identifiable {
    let title: String
    let authors: [Author]
    let coverID: Int?
    var coverImageData: Data?
    
    var id: String {
        "\(title)-\(authorName)"
    }
    
    var authorName: String {
        authors.first?.name ?? "Unknown Author"
    }
    
    var coverURL: URL? {
        guard let coverID else { return nil }
        return URL(string: "https://covers.openlibrary.org/b/id/\(coverID)-M.jpg")
    }
    
    enum CodingKeys: String, CodingKey {
        case title, authors
        case coverID = "cover_id"
        case coverImageData
    }
}

struct Author: Codable {
    let name: String
}

struct SubjectResponse: Codable {
    let works: [Book]
}
