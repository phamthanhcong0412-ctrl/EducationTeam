import Foundation
#if canImport(ObjectMapper)
import ObjectMapper
#endif

/// Singleton HTTP executor matching SwiftBaseApp (supports both ObjectMapper and Codable).
class ServerDataProvider {
    static let sharedInstance = ServerDataProvider()
    private let session: URLSession

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 60
        session = URLSession(configuration: config)
    }

    #if canImport(ObjectMapper)
    func execute<T: Mappable>(_ request: ServerRequest,
                              decode: T.Type,
                              completion: @escaping (Result<T, ServerError>) -> Void) {
        perform(request) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success(let json):
                if let object = Mapper<T>().map(JSONObject: json) {
                    completion(.success(object))
                } else {
                    completion(.failure(ServerError(message: "Parse lỗi (ObjectMapper)")))
                }
            }
        }
    }

    func executeArray<T: Mappable>(_ request: ServerRequest,
                                   decode: T.Type,
                                   completion: @escaping (Result<[T], ServerError>) -> Void) {
        perform(request) { result in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success(let json):
                if let array = Mapper<T>().mapArray(JSONObject: json) {
                    completion(.success(array))
                } else {
                    completion(.failure(ServerError(message: "Parse lỗi (ObjectMapper)")))
                }
            }
        }
    }
    #endif

    func executeCodable<T: Decodable>(_ request: ServerRequest,
                                      decode: T.Type,
                                      completion: @escaping (Result<T, ServerError>) -> Void) {
        performData(request) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let data):
                do {
                    let decoder = JSONDecoder()
                    decoder.dateDecodingStrategy = .iso8601
                    let decoded = try decoder.decode(T.self, from: data)
                    completion(.success(decoded))
                } catch {
                    completion(.failure(ServerError(message: "Parse lỗi: \(error.localizedDescription)")))
                }
            }
        }
    }

    private func perform(_ request: ServerRequest,
                         completion: @escaping (Result<Any, ServerError>) -> Void) {
        performData(request) { result in
            switch result {
            case .failure(let error):
                completion(.failure(error))
            case .success(let data):
                do {
                    let json = try JSONSerialization.jsonObject(with: data)
                    completion(.success(json))
                } catch {
                    completion(.failure(ServerError(message: "Parse lỗi: \(error.localizedDescription)")))
                }
            }
        }
    }

    private func performData(_ request: ServerRequest,
                             completion: @escaping (Result<Data, ServerError>) -> Void) {
        guard let url = URL(string: request.url) else {
            completion(.failure(ServerError(message: "URL không hợp lệ")))
            return
        }
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = request.httpMethod.rawValue
        urlRequest.timeoutInterval = request.timeOut
        request.header?.forEach { urlRequest.setValue($1, forHTTPHeaderField: $0) }
        if let params = request.parameters, request.httpMethod != .get {
            urlRequest.httpBody = try? JSONSerialization.data(withJSONObject: params)
        }
        session.dataTask(with: urlRequest) { data, response, error in
            DispatchQueue.main.async {
                if let http = response as? HTTPURLResponse, http.statusCode == 401 {
                    AppUser.shared.logout()
                    NotificationCenter.default.post(name: .didReceiveUnauthorized, object: nil)
                    completion(.failure(ServerError(message: EResponseErrorType.notAuthen.message, errorCode: .notAuthen)))
                    return
                }
                guard let data = data, error == nil else {
                    completion(.failure(ServerError(message: error?.localizedDescription ?? EResponseErrorType.offline.message, errorCode: .offline)))
                    return
                }
                completion(.success(data))
            }
        }.resume()
    }
}
