//  Created by Alexander Skorulis on 29/6/2022.

import Foundation

// MARK: - Memory footprint

@MainActor
open class HTTPService {
    
    private let baseURL: String?
    private let urlSession: URLSessionProtocol
    private let logger: HTTPLogger?
    
    @MainActor
    public init(
        baseURL: String? = nil,
        logger: HTTPLogger?,
        urlSession: URLSessionProtocol = URLSession(configuration: .default)
    ) {
        self.baseURL = baseURL
        self.logger = logger
        self.urlSession = urlSession
    }
    
    @MainActor
    open func modify(request: inout URLRequest) throws(HTTPError) {
        // Default does nothing
    }
    
}

// MARK: - Logic

public extension HTTPService {
    
    @MainActor
    func execute<R: HTTPRequest>(request: R) async throws(HTTPError) -> R.ResponseType {
        var urlRequest = try getURLRequest(req: request)
        try modify(request: &urlRequest)
        logger?.log(request: urlRequest, level: nil)
        
        // Make the network request
        let result: (Data, URLResponse)
        do {
            result = try await urlSession.data(for: urlRequest)
        } catch {
            throw HTTPError(urlError: error, statusCode: nil, payload: nil)
        }
        
        // Check that status codes are of the expected type
        let statusCode = (result.1 as? HTTPURLResponse)?.statusCode
        if let status = statusCode, status >= 400 {
            logger?.log(response: result.1, data: result.0, level: .errors)
            let errorPayload: R.ErrorType? = request.decodeError(data: result.0)            
            throw HTTPError(urlError: URLError(.badServerResponse), statusCode: status, payload: errorPayload)
        }
        
        logger?.log(response: result.1, data: result.0, level: nil)
        
        // Decode the data
        do {
            return try request.decode(data: result.0, response: result.1)
        } catch {
            throw HTTPError(urlError: error, statusCode: statusCode, payload: nil)
        }
    }
    
    private func getURLRequest<R: HTTPRequest>(req: R) throws(HTTPError) -> URLRequest {
        let url = try getURLPath(endpoint: req.endpoint)
        var components = URLComponents(url: url, resolvingAgainstBaseURL: true)!
        if req.params.count > 0 {
            components.queryItems = req.params.map { URLQueryItem(name: $0.key, value: $0.value) }
        }
        var request = URLRequest(url: components.url!)
        request.httpMethod = req.method
        request.httpBody = req.body
        request.allHTTPHeaderFields = req.headers
        return request
    }
    
    private func getURLPath(endpoint: String) throws(HTTPError) -> URL {
        if endpoint.starts(with: "https://") || endpoint.starts(with: "http://") {
            guard let url = URL(string: endpoint) else {
                throw HTTPError(.badURL)
            }
            return url
        }
        if let baseURL = baseURL, let url = URL(string: baseURL) {
            return url.appendingPathComponent(endpoint)
        }
        guard let url = URL(string: endpoint) else {
            throw HTTPError(.badURL)
        }
        return url
    }
    
}
