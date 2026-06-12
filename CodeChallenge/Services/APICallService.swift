//
//  APICallService.swift
//  CodeChallenge
//
//  Created by DA MAC M1 157 on 2023/11/10.
//
/**API CALL SERVICE
 ** 1. Identify the URL of the desired API endpoint
 **2. Retrieve JSON data from the API using URLSESSION
 **3. Decode the data into a Swift type using CODABLE and JSONDecoder
 **/

import Foundation


/**This protocol defines two generic methods for making API calls:
 **fetchResources for GET requests and postResources for POST requests.*/
protocol APICallService {
    /// A generic function to use when fetching data from a url
    ///
    /// - Parameters:
    ///   - url: The endpoint to get data from
    ///   - completion: Response from the service call in the form of a `Result<T, ServiceError>` with a ServiceError obect
    func fetchResources<T: Decodable>(url: URL) -> Result<T, APIError>
    func postResources<T: Decodable>(url: URL, body: Data?) -> Result<T, APIError>
    
}


extension APICallService {
    var apiKey: String {
        return "free_user_32Nrdpujz0B5RtrGYKfKiaiLWHi"
    }
    
    func fetchResources<T: Decodable>(url: URL) -> Result<T, APIError> {
        let internetReachability = Reachability()
        
        guard internetReachability.isInternetAvailable() else {
            return .failure(.networkError)
        }
        
        // Create request with headers
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")  // API key as header
        
        print("🌐 Fetching URL: \(url.absoluteString)")
        print("🔑 Using API Key header: \(apiKey)")
        
        do {
            let (data, response) = try URLSession.shared.synchronousDataTask(with: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                return .failure(.requestFailed)
            }
            
            print("📡 Status code: \(httpResponse.statusCode)")
            
            if let responseString = String(data: data, encoding: .utf8) {
                print("📦 Response: \(responseString)")
            }
            
            guard (200..<299).contains(httpResponse.statusCode) else {
                return .failure(.requestFailed)
            }
            
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            
            do {
                        let value = try decoder.decode(T.self, from: data)
                        return .success(value)
                    } catch let DecodingError.keyNotFound(key, context) {
                        print("❌ Key '\(key)' not found at path: \(context.codingPath)")
                        print("Debug description: \(context.debugDescription)")
                        
                        // Print the raw data as string for debugging
                        if let jsonString = String(data: data, encoding: .utf8) {
                            print("Raw JSON: \(jsonString)")
                        }
                        return .failure(.requestFailed)
                    } catch {
                        print("❌ Decoding error: \(error)")
                        return .failure(.requestFailed)
                    }

        } catch(let error) {
            print("❌ Fetch error: \(error)")
            return .failure(.requestFailed)
        }
    }
    
    func postResources<T: Decodable>(url: URL, body: Data?) -> Result<T, APIError> {
        guard Reachability().isInternetAvailable() else {
            return .failure(.networkError)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.httpBody = body
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")  // API key as header
        
        print("🌐 POST URL: \(url.absoluteString)")
        print("🔑 Using API Key header: \(apiKey)")
        
        do {
            let (data, response) = try URLSession.shared.synchronousDataTask(with: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                return .failure(.requestFailed)
            }
            
            print("📡 POST Status code: \(httpResponse.statusCode)")
            
            if let responseString = String(data: data, encoding: .utf8) {
                print("📦 POST Response: \(responseString)")
            }
            
            guard (200..<299).contains(httpResponse.statusCode) else {
                return .failure(.requestFailed)
            }
            
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            let value = try decoder.decode(T.self, from: data)
            
            return .success(value)
        } catch {
            print("❌ POST error: \(error)")
            return .failure(.requestFailed)
        }
    }
}
/**Each method takes either a URL or a URLRequest depending on whether it is a post or get**/
extension URLSession {
    func synchronousDataTask(with url: URL) throws -> (Data, URLResponse) {
        var data: Data?
        var response: URLResponse?
        var error: Error?
        
        let semaphore = DispatchSemaphore(value: 0)
        
        dataTask(with: url) {
            data = $0
            response = $1
            error = $2
            semaphore.signal()
        }.resume()
        
        semaphore.wait()
        
        if let error = error {
            throw error
        }
        
        guard let responseData = data, let response = response else {
            throw NSError(domain: "Invalid response or data", code: 0, userInfo: nil)
        }
        
        return (responseData, response)
    }
    
    func synchronousDataTask(with request: URLRequest) throws -> (Data, URLResponse) {
        var data: Data?
        var response: URLResponse?
        var error: Error?
        
        let semaphore = DispatchSemaphore(value: 0)
        
        dataTask(with: request) {
            data = $0
            response = $1
            error = $2
            semaphore.signal()
        }.resume()
        
        semaphore.wait()
        
        if let error = error {
            throw error
        }
        
        guard let responseData = data, let response = response else {
            throw NSError(domain: "Invalid response or data", code: 0, userInfo: nil)
        }
        
        return (responseData, response)
    }
}
