//
//  MockURLProtocol.swift
//  MovieBrowser
//
//  Created by Peng Wu on 2025-10-06.
//

import Foundation

class MockURLProtocol: URLProtocol {
    var error: Error?
    override class func canInit(with request: URLRequest) -> Bool {
        return true
    }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        return request
    }
    static var requestHandler: ((URLRequest) throws -> (HTTPURLResponse, Data))?
    override func stopLoading() {}
    override func startLoading() {
        do {
            guard let handler = MockURLProtocol.requestHandler else {
                throw ModelError.noHandler
            }
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            self.error = error
        }
    }
    
}
