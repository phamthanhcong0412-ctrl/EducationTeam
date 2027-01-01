import UIKit
#if canImport(Kingfisher)
import Kingfisher
#endif

extension UIImageView {
    /// Loads remote image via Kingfisher (with URLSession fallback when built without Pods).
    func setImage(url: String?, placeholder: UIImage? = nil) {
        image = placeholder
        guard let urlString = url, let remoteURL = URL(string: urlString), remoteURL.scheme?.hasPrefix("http") == true else {
            return
        }
        #if canImport(Kingfisher)
        kf.setImage(with: remoteURL, placeholder: placeholder)
        #else
        URLSession.shared.dataTask(with: remoteURL) { [weak self] data, _, _ in
            guard let data = data, let loaded = UIImage(data: data) else { return }
            DispatchQueue.main.async { self?.image = loaded }
        }.resume()
        #endif
    }
}
