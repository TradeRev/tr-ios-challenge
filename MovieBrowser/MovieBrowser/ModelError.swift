//
//  ModelError.swift
//  MovieBrowser
//
//  Created by Peng Wu on 2025-10-06.
//

import Foundation

// Could set up some string values to pop up detailed error infos
public enum ModelError: Error {
    case invalidUrlList
    case invalidUrlDetail
    case invalidUrlRecommends
    case dataFetchingError
    case decodingError
    case dataDeletionError
    case invalidRequest
    case noHandler
}
