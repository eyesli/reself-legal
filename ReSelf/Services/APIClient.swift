//
//  APIClient.swift
//  ReSelf
//
//  Alamofire based API client
//

import Foundation
import Alamofire

enum APIError: Error {
    case invalidURL
    case decoding
    case http(Int)
    case unknown
}

struct APIConfig {
    // TODO: 替换为真实 API 地址
    static let baseURL = URL(string: "https://api.example.com")!
}

final class APIClient {
    static let shared = APIClient()

    private let session: Session

    init(session: Session = .default) {
        self.session = session
    }

    var accessToken: String? {
        get { UserDefaults.standard.string(forKey: "api_access_token") }
        set { UserDefaults.standard.set(newValue, forKey: "api_access_token") }
    }

    func request<T: Decodable>(
        _ path: String,
        method: HTTPMethod = .get,
        parameters: Parameters? = nil,
        encoding: ParameterEncoding = URLEncoding.default,
        headers: HTTPHeaders? = nil
    ) async throws -> T {
        let url = APIConfig.baseURL.appendingPathComponent(path)
        var allHeaders = headers ?? HTTPHeaders()
        if let token = accessToken {
            allHeaders.add(.authorization(bearerToken: token))
        }

        let request = session.request(
            url,
            method: method,
            parameters: parameters,
            encoding: encoding,
            headers: allHeaders
        )

        let response = await request.serializingDecodable(T.self).response

        switch response.result {
        case .success(let value):
            return value
        case .failure:
            if let status = response.response?.statusCode {
                throw APIError.http(status)
            }
            throw APIError.decoding
        }
    }
}
