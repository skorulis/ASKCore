//  Created by Alex Skorulis on 7/12/2026.

import Foundation

/// Single error type used for all network requests
public struct HTTPError: LocalizedError {
    /// The internal Swift error thrown. Usually a URLError
    public let internalError: Error
    
    /// The HTTP status code (if available)
    public let statusCode: Int?
    
    /// The parsed server payload including the server error information
    public let payload: HTTPErrorPayload?
    
    public var errorDescription: String? {
        payload?.description ?? internalError.localizedDescription
    }
    
    public init(error: Error, statusCode: Int?, payload: HTTPErrorPayload?) {
        self.internalError = error
        self.statusCode = statusCode
        self.payload = payload
    }
    
    /// Helper function when the only data available is a URLError.Code
    public init(_ code: URLError.Code) {
        self.internalError = URLError(code)
        self.statusCode = nil
        self.payload = nil
    }
    
    /// The core URLError code if set
    public var urlErrorCode: URLError.Code? {
        return (internalError as? URLError)?.code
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
