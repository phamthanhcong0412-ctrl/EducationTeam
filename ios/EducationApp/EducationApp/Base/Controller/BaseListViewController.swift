import UIKit

/// Base list controller with UITableView + pull-to-refresh matching SwiftBaseApp.
open class BaseListViewController: BaseViewController, UITableViewDataSource, UITableViewDelegate {
    let tableView = UITableView(frame: .zero, style: .plain)
    private let refreshControl = UIRefreshControl()

    open var numberOfItems: Int { 0 }
    open func registerCells() {}
    open func cell(for tableView: UITableView, at indexPath: IndexPath) -> UITableViewCell {
        UITableViewCell()
    }
    open func didSelectRow(at indexPath: IndexPath) {}
    open func onRefresh() { endRefresh() }

    open override func viewDidLoad() {
        super.viewDidLoad()
        setupTableView()
        registerCells()
    }

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 72
        tableView.tableFooterView = UIView()
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        tableView.refreshControl = refreshControl
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    @objc private func handleRefresh() { onRefresh() }

    func endRefresh() {
        if refreshControl.isRefreshing { refreshControl.endRefreshing() }
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        numberOfItems
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        cell(for: tableView, at: indexPath)
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        didSelectRow(at: indexPath)
    }
}
