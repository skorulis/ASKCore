//  Created by Alex Skorulis on 7/12/2026.

import Foundation

/// Single error type used for all network requests
public struct HTTPError: LocalizedError {
    /// The internal Swift error thrown
    public let urlError: Error
    
    /// The HTTP status code (if available)
    public let statusCode: Int?
    
    /// The parsed server payload including the server error information
    public let payload: HTTPErrorPayload?
    
    public var errorDescription: String? {
        payload?.description ?? urlError.localizedDescription
    }
    
    public init(urlError: Error, statusCode: Int?, payload: HTTPErrorPayload?) {
        self.urlError = urlError
        self.statusCode = statusCode
        self.payload = payload
    }
    
    /// Helper function when the only data available is a URLError.Code
    public init(_ code: URLError.Code) {
        self.urlError = URLError(code)
        self.statusCode = nil
        self.payload = nil
    }
}

public protocol HTTPErrorPayload: Decodable, Sendable {
    var description: String? { get }
}

/// Default error structure for server returned messages
public struct ASKErrorPayload: HTTPErrorPayload, Decodable {
    
    /// The user facing message describing this error
    public let message: String
    
    /// The unique code that can be used for code decisions based on this error
    public let code: String?
    
    // Protocol implementation
    public var description: String? { message }
}
