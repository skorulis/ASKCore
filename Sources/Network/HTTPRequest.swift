//  Created by Alexander Skorulis on 29/6/2022.

import Foundation

public protocol HTTPRequest {
    
    associatedtype ResponseType
    associatedtype ErrorType: HTTPErrorPayload = ASKErrorPayload
    
    var endpoint: String { get }
    var method: String { get }
    var body: Data? { get }
    var headers: [String: String] { get }
    var params: [String: String] { get }
    func decode(data: Data, response: URLResponse) throws -> ResponseType
    func decodeError(data: Data) -> ErrorType?
    
}

public extension HTTPRequest {
    func decodeError(data: Data) -> ErrorType? {
        return try? JSONDecoder().decode(ErrorType.self, from: data)
    }
    
    /// Default to no params
    var params: [String: String] { [:] }
    
    /// Default to no headers
    var headers: [String: String] { [:] }
    
    /// Default to no body
    var body: Data? { nil }
}

// Default implementations for JSON
public extension HTTPRequest where ResponseType: Decodable {
    
    func decode(data: Data, response: URLResponse) throws -> ResponseType {
        return try JSONDecoder().decode(ResponseType.self, from: data)
    }
}
