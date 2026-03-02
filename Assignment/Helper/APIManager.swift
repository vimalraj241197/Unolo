//
//  APIManager.swift
//  unolo Assignment
//
//  Created by vimal raj on 28/02/26.
//

import Foundation
import SwiftyJSON

class APIManager {
    
    static let configuration = URLSessionConfiguration.default
    static let baseUrl = "https://jsonplaceholder.typicode.com"
    
    enum ApiResult {
        case success(JSON)
        case failure(RequestError)
    }
    
    enum HTTPMethod: String {
        case options = "OPTIONS"
        case get     = "GET"
        case head    = "HEAD"
        case post    = "POST"
        case put     = "PUT"
        case patch   = "PATCH"
        case delete  = "DELETE"
        case trace   = "TRACE"
        case connect = "CONNECT"
    }
    
    enum RequestError: Error {
        case unknownError
        case connectionError
        case authorizationError(JSON)
        case invalidRequest
        case notFound
        case invalidResponse
        case serverError
        case serverUnavailable
    }
    
    static func requestData(url: String, method: HTTPMethod, data: Data?, completion: @escaping (ApiResult)->Void) {
        
        var urlRequest = URLRequest(url: URL(string: baseUrl+url)!, cachePolicy: .reloadIgnoringLocalAndRemoteCacheData, timeoutInterval: 20)
        urlRequest.httpMethod = method.rawValue
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("gzip", forHTTPHeaderField: "Accept-encoding")
        urlRequest.httpBody = data
        
        configuration.timeoutIntervalForResource = 300
        configuration.waitsForConnectivity = true
        
        
        URLSession(configuration: configuration).dataTask(with: urlRequest) {
            (data, response, error) in
            if let error = error {
                print(error)
                completion(ApiResult.failure(.connectionError))
            } else if let data = data ,let responseCode = response as? HTTPURLResponse {
                do {
                    let responseJson = try JSON(data: data)
                    print("URL ==> \(baseUrl+url)\n ==> responseJSON : \(responseJson)")
                switch responseCode.statusCode {
                    case 200:
                        completion(ApiResult.success(responseJson))
                    case 400...499:
                        if(responseCode.statusCode == 401){
                            completion(ApiResult.failure(.authorizationError(responseJson)))
                        }else{
                            completion(ApiResult.failure(.serverError))
                        }
                    case 500...599:
                        completion(ApiResult.failure(.serverError))
                    default:
                        completion(ApiResult.failure(.unknownError))
                        break
                    }
                }
                catch let parseJSONError {
                    completion(ApiResult.failure(.unknownError))
                    print("error on parsing request to JSON : \(parseJSONError)")
                }
            }
        }.resume()
    }
}

public enum APIError {
    case internetError(String)
    case serverMessage(String)
    case unauthorizedError(String)
}
