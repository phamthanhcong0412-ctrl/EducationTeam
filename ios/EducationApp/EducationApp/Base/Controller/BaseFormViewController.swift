import UIKit

/// Base form controller with Prev/Next/Done keyboard toolbar matching SwiftBaseApp.
open class BaseFormViewController: BaseViewController {
    private var allTextFields: [UITextField] = []

    func setupKeyboardToolbar(for fields: [UITextField]) {
        allTextFields = fields
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let prev = UIBarButtonItem(image: UIImage(systemName: "chevron.up"), style: .plain,
                                   target: self, action: #selector(focusPrev))
        let next = UIBarButtonItem(image: UIImage(systemName: "chevron.down"), style: .plain,
                                   target: self, action: #selector(focusNext))
        let flex = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let done = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(dismissKeyboard))
        toolbar.items = [prev, next, flex, done]
        fields.forEach { $0.inputAccessoryView = toolbar }
    }

    @objc private func focusPrev() { move(by: -1) }
    @objc private func focusNext() { move(by: 1) }

    private func move(by delta: Int) {
        guard let current = allTextFields.first(where: { $0.isFirstResponder }),
              let index = allTextFields.firstIndex(of: current) else { return }
        let target = index + delta
        if target >= 0 && target < allTextFields.count {
            allTextFields[target].becomeFirstResponder()
        } else {
            view.endEditing(true)
        }
    }

    @objc func dismissKeyboard() { view.endEditing(true) }

    func firstEmptyField(among fields: [UITextField]) -> UITextField? {
        fields.first { ($0.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }
}
