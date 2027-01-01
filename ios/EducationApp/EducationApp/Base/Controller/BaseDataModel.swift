import Foundation

/// Tracks active network tasks and cancels them when the owning ViewController deinitializes.
class BaseDataModel {
    private var requests: [URLSessionDataTask] = []

    func track(_ task: URLSessionDataTask) {
        requests.append(task)
    }

    func removeAllRequest() {
        requests.forEach { $0.cancel() }
        requests.removeAll()
    }
}
