//
//  MovieDetailsAPITests.swift
//  MovieBrowserTests
//
//  Created by Peng Wu on 2025-10-06.
//

import XCTest
@testable import MovieBrowser

final class MovieDetailsAPITests: XCTestCase {

    var session: URLSession!
    var viewModel: ViewModel!
    let jsonString = """
{
  "id": 1,
  "name": "Avengers: Endgame",
  "Description": "After the devastating events of Avengers: Infinity War (2018), the universe is in ruins. With the help of remaining allies, the Avengers assemble once more in order to reverse Thanos' actions and restore balance to the universe.",
  "Notes": "After the devastating events of Avengers: Infinity War (2018), the universe is in ruins due to the efforts of the Mad Titan, Thanos. With the help of remaining allies, the Avengers must assemble once more in order to undo Thanos's actions and undo the chaos to the universe, no matter what consequences may be in store, and no matter who they face...",
  "Rating": 8.4,
  "picture": "https://raw.githubusercontent.com/TradeRev/tr-ios-challenge/master/details/1.jpg",
  "releaseDate": 1556236800
}

"""
    
    override func setUpWithError() throws {
        try super.setUpWithError()
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        session = URLSession(configuration: configuration)
        let persistence = PersistenceController(inMemory: true)
        viewModel = ViewModel(session: session, persistentController: persistence)
        let data = jsonString.data(using: .utf8)!
        MockURLProtocol.requestHandler = { request in
            let url = request.url!
            let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (response, data)
        }
    }

    override func tearDownWithError() throws {
        session = nil
        viewModel = nil
        try super.tearDownWithError()
    }

    // Test get movie details API
    func testFetchingMovieDetails() async throws {
        try await viewModel.fetchMoviewDetails(by: 1)
        XCTAssertNil(viewModel.error, "No error should be encountered")
        XCTAssertEqual(viewModel.presentDetails?.rating, 8.4, "The movie should have a rating of 8.4")
        XCTAssertEqual(viewModel.presentDetails?.id, 1, "The movie should have an id of 1")
        XCTAssertNil(viewModel.recommendDetails, "There should be no recommended movies")
    }

    // Test get movie recommendations API
    func testFetchingRecommendedMovieDetails() async throws {
        try await viewModel.fetchMoviewDetails(by: 1, isRecommended: true)
        XCTAssertNil(viewModel.error, "No error should be encountered")
        XCTAssertEqual(viewModel.recommendDetails?.name, "Avengers: Endgame", "The recommended movie should have a name of 'Avengers: Endgame'")
        XCTAssertEqual(viewModel.recommendDetails?.rating, 8.4, "The recommended movie should have a rating of 8.4")
        XCTAssertNil(viewModel.presentDetails, "There should be only recommended movies details existed")
    }
    
}

