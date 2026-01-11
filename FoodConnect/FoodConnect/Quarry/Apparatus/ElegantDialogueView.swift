//
//  ElegantDialogueView.swift
//  FoodConnect
//
//  Custom designed dialog/popup views
//

import UIKit

// MARK: - Dialogue Action Model
struct DialogueActionItem {
    let inscription: String
    let aesthetics: PushButtonAesthetics
    let executionHandler: (() -> Void)?

    init(inscription: String, aesthetics: PushButtonAesthetics = .verdantPrimary, handler: (() -> Void)? = nil) {
        self.inscription = inscription
        self.aesthetics = aesthetics
        self.executionHandler = handler
    }
}

// MARK: - Elegant Dialogue View
class ElegantDialogueView: UIView {

    // MARK: - UI Components
    private let obscuringBackdrop: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let dialogueContainer: UIView = {
        let view = UIView()
        view.backgroundColor = ChromaticPalette.buttercreamCard
        view.layer.cornerRadius = DimensionalMetrics.grandeurRadius
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let emblemImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let headlineLabel: UILabel = {
        let label = UILabel()
        label.font = TypographySpec.grandeurFont(weight: .bold)
        label.textColor = ChromaticPalette.obsidianInk
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let narrativeLabel: UILabel = {
        let label = UILabel()
        label.font = TypographySpec.standardFont(weight: .regular)
        label.textColor = ChromaticPalette.slateWhisper
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let actionButtonStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = DimensionalMetrics.regularSpacing
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    private var dismissalHandler: (() -> Void)?

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        assembleSubviews()
        establishConstraints()
        configureGestures()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup

    private func assembleSubviews() {
        addSubview(obscuringBackdrop)
        addSubview(dialogueContainer)
        dialogueContainer.addSubview(emblemImageView)
        dialogueContainer.addSubview(headlineLabel)
        dialogueContainer.addSubview(narrativeLabel)
        dialogueContainer.addSubview(actionButtonStack)

        applyShadowToContainer()
    }

    private func applyShadowToContainer() {
        dialogueContainer.layer.shadowColor = UIColor.black.cgColor
        dialogueContainer.layer.shadowOffset = CGSize(width: 0, height: 8)
        dialogueContainer.layer.shadowRadius = 16
        dialogueContainer.layer.shadowOpacity = 0.25
    }

    private func establishConstraints() {
        NSLayoutConstraint.activate([
            obscuringBackdrop.topAnchor.constraint(equalTo: topAnchor),
            obscuringBackdrop.leadingAnchor.constraint(equalTo: leadingAnchor),
            obscuringBackdrop.trailingAnchor.constraint(equalTo: trailingAnchor),
            obscuringBackdrop.bottomAnchor.constraint(equalTo: bottomAnchor),

            dialogueContainer.centerXAnchor.constraint(equalTo: centerXAnchor),
            dialogueContainer.centerYAnchor.constraint(equalTo: centerYAnchor),
            dialogueContainer.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 0.85),

            emblemImageView.topAnchor.constraint(equalTo: dialogueContainer.topAnchor, constant: DimensionalMetrics.expansiveSpacing),
            emblemImageView.centerXAnchor.constraint(equalTo: dialogueContainer.centerXAnchor),
            emblemImageView.widthAnchor.constraint(equalToConstant: 80),
            emblemImageView.heightAnchor.constraint(equalToConstant: 80),

            headlineLabel.topAnchor.constraint(equalTo: emblemImageView.bottomAnchor, constant: DimensionalMetrics.commodiousSpacing),
            headlineLabel.leadingAnchor.constraint(equalTo: dialogueContainer.leadingAnchor, constant: DimensionalMetrics.expansiveSpacing),
            headlineLabel.trailingAnchor.constraint(equalTo: dialogueContainer.trailingAnchor, constant: -DimensionalMetrics.expansiveSpacing),

            narrativeLabel.topAnchor.constraint(equalTo: headlineLabel.bottomAnchor, constant: DimensionalMetrics.compactSpacing),
            narrativeLabel.leadingAnchor.constraint(equalTo: dialogueContainer.leadingAnchor, constant: DimensionalMetrics.expansiveSpacing),
            narrativeLabel.trailingAnchor.constraint(equalTo: dialogueContainer.trailingAnchor, constant: -DimensionalMetrics.expansiveSpacing),

            actionButtonStack.topAnchor.constraint(equalTo: narrativeLabel.bottomAnchor, constant: DimensionalMetrics.expansiveSpacing),
            actionButtonStack.leadingAnchor.constraint(equalTo: dialogueContainer.leadingAnchor, constant: DimensionalMetrics.expansiveSpacing),
            actionButtonStack.trailingAnchor.constraint(equalTo: dialogueContainer.trailingAnchor, constant: -DimensionalMetrics.expansiveSpacing),
            actionButtonStack.bottomAnchor.constraint(equalTo: dialogueContainer.bottomAnchor, constant: -DimensionalMetrics.expansiveSpacing)
        ])
    }

    private func configureGestures() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(backdropTapped))
        obscuringBackdrop.addGestureRecognizer(tapGesture)
    }

    @objc private func backdropTapped() {
        concealWithAnimation()
    }

    // MARK: - Configuration

    func configureDialogue(
        headline: String,
        narrative: String,
        emblemSystemName: String? = nil,
        emblemImage: UIImage? = nil,
        actions: [DialogueActionItem],
        dismissHandler: (() -> Void)? = nil
    ) {
        headlineLabel.text = headline
        narrativeLabel.text = narrative
        self.dismissalHandler = dismissHandler

        if let systemName = emblemSystemName {
            let config = UIImage.SymbolConfiguration(pointSize: 48, weight: .medium)
            emblemImageView.image = UIImage(systemName: systemName, withConfiguration: config)
            emblemImageView.tintColor = ChromaticPalette.verdantMeadow
        } else if let image = emblemImage {
            emblemImageView.image = image
        }

        populateActionButtons(actions)
    }

    private func populateActionButtons(_ actions: [DialogueActionItem]) {
        actionButtonStack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        for action in actions {
            let button = OrnatePushButton(aesthetics: action.aesthetics, inscription: action.inscription)
            button.heightAnchor.constraint(equalToConstant: DimensionalMetrics.conventionalButton).isActive = true
            button.addAction(UIAction { [weak self] _ in
                action.executionHandler?()
                self?.concealWithAnimation()
            }, for: .touchUpInside)

            actionButtonStack.addArrangedSubview(button)
        }
    }

    // MARK: - Presentation

    func manifestWithAnimation(in parentView: UIView) {
        frame = parentView.bounds
        parentView.addSubview(self)

        obscuringBackdrop.alpha = 0
        dialogueContainer.alpha = 0
        dialogueContainer.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)

        UIView.animate(
            withDuration: TemporalCadence.standard,
            delay: 0,
            usingSpringWithDamping: 0.7,
            initialSpringVelocity: 0.5,
            options: [.curveEaseOut]
        ) {
            self.obscuringBackdrop.alpha = 1
            self.dialogueContainer.alpha = 1
            self.dialogueContainer.transform = .identity
        }
    }

    func concealWithAnimation() {
        UIView.animate(
            withDuration: TemporalCadence.brisk,
            animations: {
                self.obscuringBackdrop.alpha = 0
                self.dialogueContainer.alpha = 0
                self.dialogueContainer.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
            },
            completion: { _ in
                self.removeFromSuperview()
                self.dismissalHandler?()
            }
        )
    }
}

// MARK: - Game Result Dialog
class TriumphDefeatDialogue: ElegantDialogueView {

    private let confettiEmitter = CAEmitterLayer()

    func configureVictoryDialogue(score: Int, isNewHighScore: Bool, retryHandler: @escaping () -> Void, exitHandler: @escaping () -> Void) {
        var headline = "Fantastic!"
        var narrative = "You scored \(score) points!"

        if isNewHighScore {
            headline = "New High Score!"
            narrative = "Amazing! You achieved \(score) points!"
        }

        configureDialogue(
            headline: headline,
            narrative: narrative,
            emblemSystemName: "star.fill",
            actions: [
                DialogueActionItem(inscription: "Play Again", aesthetics: .verdantPrimary, handler: retryHandler),
                DialogueActionItem(inscription: "Exit", aesthetics: .transparentGhost, handler: exitHandler)
            ]
        )

        if isNewHighScore {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                self.initiateConfettiCelebration()
            }
        }
    }

    func configureDefeatDialogue(score: Int, retryHandler: @escaping () -> Void, exitHandler: @escaping () -> Void) {
        configureDialogue(
            headline: "Game Over",
            narrative: "You scored \(score) points.\nBetter luck next time!",
            emblemSystemName: "xmark.circle.fill",
            actions: [
                DialogueActionItem(inscription: "Try Again", aesthetics: .coralQuaternary, handler: retryHandler),
                DialogueActionItem(inscription: "Exit", aesthetics: .transparentGhost, handler: exitHandler)
            ]
        )
    }

    func configureTimeUpDialogue(score: Int, highScore: Int, retryHandler: @escaping () -> Void, exitHandler: @escaping () -> Void) {
        let isNewRecord = score > highScore

        configureDialogue(
            headline: isNewRecord ? "New Record!" : "Time's Up!",
            narrative: "Final Score: \(score)\nHigh Score: \(max(score, highScore))",
            emblemSystemName: "timer",
            actions: [
                DialogueActionItem(inscription: "Play Again", aesthetics: .ceruleanTertiary, handler: retryHandler),
                DialogueActionItem(inscription: "Exit", aesthetics: .transparentGhost, handler: exitHandler)
            ]
        )

        if isNewRecord {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                self.initiateConfettiCelebration()
            }
        }
    }

    private func initiateConfettiCelebration() {
        confettiEmitter.emitterPosition = CGPoint(x: bounds.midX, y: -10)
        confettiEmitter.emitterShape = .line
        confettiEmitter.emitterSize = CGSize(width: bounds.width, height: 1)

        let colors: [UIColor] = [
            ChromaticPalette.verdantMeadow,
            ChromaticPalette.sunflowerGlow,
            ChromaticPalette.tangerineZest,
            ChromaticPalette.coralBlossom,
            ChromaticPalette.ceruleanSky,
            ChromaticPalette.lavenderMist
        ]

        var cells: [CAEmitterCell] = []

        for color in colors {
            let cell = CAEmitterCell()
            cell.birthRate = 6
            cell.lifetime = 8
            cell.velocity = 150
            cell.velocityRange = 50
            cell.emissionLongitude = .pi
            cell.emissionRange = .pi / 4
            cell.spin = 2
            cell.spinRange = 3
            cell.scale = 0.5
            cell.scaleRange = 0.25
            cell.color = color.cgColor

            // Create a simple rectangle for confetti
            let size = CGSize(width: 10, height: 10)
            UIGraphicsBeginImageContextWithOptions(size, false, 0)
            color.setFill()
            UIRectFill(CGRect(origin: .zero, size: size))
            let image = UIGraphicsGetImageFromCurrentImageContext()
            UIGraphicsEndImageContext()

            cell.contents = image?.cgImage
            cells.append(cell)
        }

        confettiEmitter.emitterCells = cells
        layer.addSublayer(confettiEmitter)

        // Stop after 2 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.confettiEmitter.birthRate = 0
        }
    }
}
