import Foundation

/// Data source switch: `.mock` runs out-of-the-box on Simulator; `.remote` calls real API via ServerDataProvider.
enum DataSourceMode: String {
    case mock
    case remote
}

/// Build environment configuration matching SwiftBaseApp.
enum BuildConfigEnum {
    case local, test, release

    static var current: BuildConfigEnum { .test }
    static var dataSourceMode: DataSourceMode { .mock }

    var baseUrl: String {
        switch self {
        case .local:   return "https://api.education-app.local/v1/"
        case .test:    return "https://api-staging.education-app.example.com/v1/"
        case .release: return "https://api.education-app.example.com/v1/"
        }
    }
}

/// API module paths matching SwiftBaseApp.
enum APIModule {
    case catalog, learning, group, account

    var path: String {
        switch self {
        case .catalog:  return "catalog/"
        case .learning: return "learning/"
        case .group:    return "groups/"
        case .account:  return "account/"
        }
    }

    var url: String { BuildConfigEnum.current.baseUrl + path }
}
