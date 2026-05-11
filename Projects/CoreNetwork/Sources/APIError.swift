import Foundation

public enum APIError: Error {
    case invalidURL
    case invalidResponse
    case unacceptableStatusCode(Int, Data)
    case decodingFailed(Error)
    case transport(Error)
}

