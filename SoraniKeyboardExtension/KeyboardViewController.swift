import UIKit
import AudioToolbox

final class KeyboardViewController: UIInputViewController {

    private enum KeyboardPage {
        case letters
        case shiftedLetters
        case numbers
    }

    private var currentPage: KeyboardPage = .letters
    private let stackView = UIStackView()
    private let haptic = UIImpactFeedbackGenerator(style: .light)
    private var deleteTimer: Timer?
    private var popupView: UILabel?

    private let letterRows: [[String]] = [
        ["ض", "ص", "ث", "ق", "ف", "غ", "ع", "ه", "خ", "ح", "ج"],
        ["ش", "س", "ی", "ب", "ل", "ا", "ت", "ن", "م", "ک", "گ"],
        ["⇧", "ز", "ر", "ذ", "د", "ئ", "و", "ە", "ڤ", "پ", "چ", "⌫"]
    ]

    private let shiftedLetterRows: [[String]] = [
        ["١", "٢", "٣", "٤", "٥", "٦", "٧", "٨", "٩", "٠"],
        ["ڕ", "ڵ", "ۆ", "ێ", "ژ", "ئ", "ؤ", "إ", "أ", "آ"],
        ["⇧", "؟", "!", "،", "؛", ".", "«", "»", "(", ")", "⌫"]
    ]

    private let numberRows: [[String]] = [
        ["١", "٢", "٣", "٤", "٥", "٦", "٧", "٨", "٩", "٠"],
        ["-", "/", ":", "؛", "(", ")", "د.ع", "&", "@", "\""],
        ["ABC", ".", "،", "؟", "!", "'", "«", "»", "⌫"]
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        haptic.prepare()
        setupContainer()
        rebuildKeys()
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        rebuildKeys()
    }

    private func setupContainer() {
        stackView.axis = .vertical
        stackView.distribution = .fillEqually
        stackView.spacing = 7
        stackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -4),
            stackView.topAnchor.constraint(equalTo: view.topAnchor, constant: 8),
            stackView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -6),
            view.heightAnchor.constraint(equalToConstant: 220)
        ])
    }

    private func rebuildKeys() {
        hideKeyPopup()
        stackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let isDark = traitCollection.userInterfaceStyle == .dark
        view.backgroundColor = isDark
            ? UIColor(red: 0.11, green: 0.11, blue: 0.12, alpha: 1.0)
            : UIColor(red: 0.82, green: 0.83, blue: 0.85, alpha: 1.0)

        let rows: [[String]]
        switch currentPage {
        case .letters: rows = letterRows
        case .shiftedLetters: rows = shiftedLetterRows
        case .numbers: rows = numberRows
        }

        for row in rows {
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.distribution = .fillEqually
            rowStack.spacing = 5
            for title in row {
                let isSpecial = ["⇧", "⌫", "ABC"].contains(title)
                let btn = makeKeyButton(title: title, isSpecial: isSpecial, isDark: isDark)
                rowStack.addArrangedSubview(btn)
            }
            stackView.addArrangedSubview(rowStack)
        }

        let bottomRow = UIStackView()
        bottomRow.axis = .horizontal
        bottomRow.spacing = 6

        let modeTitle = (currentPage == .numbers) ? "کوردی" : "١٢٣"
        let modeBtn = makeKeyButton(title: modeTitle, isSpecial: true, isDark: isDark)
        let globeBtn = makeKeyButton(title: "🌐", isSpecial: true, isDark: isDark)
        let spaceBtn = makeKeyButton(title: "بۆشایی", isSpecial: false, isDark: isDark)
        let returnBtn = makeKeyButton(title: "⏎", isSpecial: true, isDark: isDark)

        modeBtn.widthAnchor.constraint(equalToConstant: 56).isActive = true
        globeBtn.widthAnchor.constraint(equalToConstant: 44).isActive = true
        returnBtn.widthAnchor.constraint(equalToConstant: 72).isActive = true

        [modeBtn, globeBtn, spaceBtn, returnBtn].forEach { bottomRow.addArrangedSubview($0) }
        stackView.addArrangedSubview(bottomRow)
    }

    private func makeKeyButton(title: String, isSpecial: Bool, isDark: Bool) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: isSpecial ? 16 : 20, weight: .regular)
        button.layer.cornerRadius = 5
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 1)
        button.layer.shadowOpacity = isDark ? 0.45 : 0.25
        button.layer.shadowRadius = 0

        if isDark {
            button.backgroundColor = isSpecial
                ? UIColor(red: 0.17, green: 0.17, blue: 0.18, alpha: 1.0)
                : UIColor(red: 0.29, green: 0.29, blue: 0.30, alpha: 1.0)
            button.setTitleColor(.white, for: .normal)
        } else {
            button.backgroundColor = isSpecial
                ? UIColor(red: 0.67, green: 0.70, blue: 0.75, alpha: 1.0)
                : .white
            button.setTitleColor(.black, for: .normal)
        }

        button.addTarget(self, action: #selector(keyTouchDown(_:)), for: .touchDown)
        button.addTarget(self, action: #selector(keyTouchUp(_:)), for: [.touchUpInside])
        button.addTarget(self, action: #selector(keyTouchCancel(_:)), for: [.touchUpOutside, .touchCancel])
        return button
    }

    @objc private func keyTouchDown(_ sender: UIButton) {
        guard let title = sender.title(for: .normal) else { return }
        haptic.impactOccurred()
        AudioServicesPlaySystemSound(1104)

        if title == "⌫" {
            deleteTimer?.invalidate()
            deleteTimer = Timer.scheduledTimer(withTimeInterval: 0.4, repeats: false) { [weak self] _ in
                self?.deleteTimer = Timer.scheduledTimer(withTimeInterval: 0.08, repeats: true) { [weak self] _ in
                    self?.textDocumentProxy.deleteBackward()
                }
            }
        } else if !["⇧", "ABC", "کوردی", "١٢٣", "🌐", "بۆشایی", "⏎"].contains(title) {
            showKeyPopup(for: sender, text: title)
        }
    }

    @objc private func keyTouchCancel(_ sender: UIButton) {
        deleteTimer?.invalidate()
        deleteTimer = nil
        hideKeyPopup()
    }

    @objc private func keyTouchUp(_ sender: UIButton) {
        deleteTimer?.invalidate()
        deleteTimer = nil
        hideKeyPopup()

        guard let title = sender.title(for: .normal) else { return }
        switch title {
        case "⌫":
            textDocumentProxy.deleteBackward()
        case "⏎":
            textDocumentProxy.insertText("\n")
        case "بۆشایی":
            textDocumentProxy.insertText(" ")
        case "🌐":
            advanceToNextInputMode()
        case "⇧":
            currentPage = (currentPage == .letters) ? .shiftedLetters : .letters
            rebuildKeys()
        case "١٢٣":
            currentPage = .numbers
            rebuildKeys()
        case "کوردی", "ABC":
            currentPage = .letters
            rebuildKeys()
        default:
            textDocumentProxy.insertText(title)
            if currentPage == .shiftedLetters {
                currentPage = .letters
                rebuildKeys()
            }
        }
    }

    private func showKeyPopup(for button: UIButton, text: String) {
        hideKeyPopup()
        let isDark = traitCollection.userInterfaceStyle == .dark
        let frameInView = button.convert(button.bounds, to: view)
        let popupW = max(frameInView.width + 14, 44)
        let popupH: CGFloat = 52
        let popup = UILabel(frame: CGRect(
            x: frameInView.midX - popupW / 2,
            y: frameInView.minY - popupH - 4,
            width: popupW,
            height: popupH
        ))
        popup.text = text
        popup.textAlignment = .center
        popup.font = .systemFont(ofSize: 28, weight: .regular)
        popup.layer.cornerRadius = 8
        popup.layer.masksToBounds = false
        popup.layer.backgroundColor = (isDark ? UIColor(red: 0.34, green: 0.34, blue: 0.36, alpha: 1.0) : UIColor.white).cgColor
        popup.textColor = isDark ? .white : .black
        popup.layer.shadowColor = UIColor.black.cgColor
        popup.layer.shadowOffset = CGSize(width: 0, height: 2)
        popup.layer.shadowOpacity = 0.28
        popup.layer.shadowRadius = 4
        view.addSubview(popup)
        popupView = popup
    }

    private func hideKeyPopup() {
        popupView?.removeFromSuperview()
        popupView = nil
    }
}
