//
//  MovieListAPITests.swift
//  MovieBrowserTests
//
//  Created by Peng Wu on 2025-10-04.
//

import XCTest
@testable import MovieBrowser

final class MovieListAPITests: XCTestCase {

    var session: URLSession!
    var viewModel: ViewModel!
    let jsonString = """
{
  "movies": [
    {
      "id": 1,
      "name": "Avengers: Endgame",
      "thumbnail": "https://raw.githubusercontent.com/TradeRev/tr-ios-challenge/master/1.jpg",
      "year": 2019
    },
    {
      "id": 2,
      "name": "Home Alone",
      "thumbnail": "https://raw.githubusercontent.com/TradeRev/tr-ios-challenge/master/2.jpg",
      "year": 1990
    },
    {
      "id": 3,
      "name": "Inception",
      "thumbnail": "https://raw.githubusercontent.com/TradeRev/tr-ios-challenge/master/3.jpg",
      "year": 2010
    },
    {
      "id": 4,
      "name": "Toy Story",
      "thumbnail": "https://raw.githubusercontent.com/TradeRev/tr-ios-challenge/master/4.jpg",
      "year": 1995
    },
    {
      "id": 5,
      "name": "The Dark Knight",
      "thumbnail": "https://raw.githubusercontent.com/TradeRev/tr-ios-challenge/master/5.jpg",
      "year": 2008
    }
  ]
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

    func testFetchingMovieListData() async {
        await viewModel.refreshData()
        XCTAssertNil(viewModel.error, "No error should be encountered")
        XCTAssertEqual(viewModel.list.count, 5, "There should be 5 movies info in the fetched data")
        XCTAssertEqual(viewModel.list.first?.name, "Avengers: Endgame", "The first movie should have a name of 'Avengers: Endgame'")
        
    }
    
    
}

