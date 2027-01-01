import UIKit
#if canImport(Kingfisher)
import Kingfisher
#endif

/// Cache manager singleton matching SwiftBaseApp.
final class CacheManager {
    static let shared = CacheManager()
    private init() {}

    func clearCache(completion: (() -> Void)? = nil) {
        #if canImport(Kingfisher)
        ImageCache.default.clearMemoryCache()
        ImageCache.default.clearDiskCache()
        #endif
        URLCache.shared.removeAllCachedResponses()
        let tempDir = FileManager.default.temporaryDirectory
        if let items = try? FileManager.default.contentsOfDirectory(at: tempDir, includingPropertiesForKeys: nil) {
            items.forEach { try? FileManager.default.removeItem(at: $0) }
        }
        completion?()
    }
}
