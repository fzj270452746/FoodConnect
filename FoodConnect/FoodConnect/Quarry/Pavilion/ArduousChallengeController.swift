//
//  ArduousChallengeController.swift
//  FoodConnect
//
//  Challenge Mode game view controller
//

import UIKit

// MARK: - Arduous Challenge Controller (Challenge Mode)
class ArduousChallengeController: UIViewController {

    // MARK: - Properties
    private var gameSession: GameSessionData!
    private var creatureCards: [CreaturePortraitCard] = []
    private var nourishmentCards: [NourishmentWordCard] = []

    // MARK: - UI Components

    private let gradientBackdrop: CAGradientLayer = {
        let gradient = CAGradientLayer()
        gradient.colors = [
            ChromaticPalette.honeydewFrost.cgColor,
            ChromaticPalette.parchmentCream.cgColor
        ]
        gradient.startPoint = CGPoint(x: 0.5, y: 0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1)
        return gradient
    }()

    private let navigationBar: UIView = {
        let view = UIView()
        view.backgroundColor = ChromaticPalette.verdantMeadow
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let retreatButton: UIButton = {
        let button = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .medium)
        button.setImage(UIImage(systemName: "xmark", withConfiguration: config), for: .normal)
        button.tintColor = .white
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let modeTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Challenge Mode"
        label.font = TypographySpec.enlargedFont(weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let scoreContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = ChromaticPalette.buttercreamCard
        view.layer.cornerRadius = DimensionalMetrics.standardRadius
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 4
        view.layer.shadowOpacity = 0.1
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let scoreIconView: UIImageView = {
        let imageView = UIImageView()
        let config = UIImage.SymbolConfiguration(pointSize: 24, weight: .medium)
        imageView.image = UIImage(systemName: "star.fill", withConfiguration: config)
        imageView.tintColor = ChromaticPalette.sunflowerGlow
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let scoreValueLabel: UILabel = {
        let label = UILabel()
        label.text = "0"
        label.font = TypographySpec.scoreLabelFont
        label.textColor = ChromaticPalette.obsidianInk
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let instructionLabel: UILabel = {
        let label = UILabel()
        label.text = "Connect each animal to its favorite food"
        label.font = TypographySpec.compactFont(weight: .medium)
        label.textColor = ChromaticPalette.slateWhisper
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let gameAreaContainer: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let creaturesColumn: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.distribution = .equalSpacing
        stack.spacing = DimensionalMetrics.compactSpacing
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    private let nourishmentsColumn: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.distribution = .equalSpacing
        stack.spacing = DimensionalMetrics.compactSpacing
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    private let linkageCanvas: LinkageCanvasView = {
        let canvas = LinkageCanvasView()
        canvas.translatesAutoresizingMaskIntoConstraints = false
        return canvas
    }()

    private let verifyButton: OrnatePushButton = {
        let button = OrnatePushButton(aesthetics: .verdantPrimary, inscription: "Verify All")
        button.translatesAutoresizingMaskIntoConstraints = false
        button.isEnabled = false
        button.alpha = 0.5
        return button
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        initializeGameSession()
        assembleViewHierarchy()
        establishLayoutConstraints()
        configureInteractions()
        populateGameBoard()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientBackdrop.frame = view.bounds
    }

    // MARK: - Setup

    private func initializeGameSession() {
        gameSession = GameSessionData(variant: .arduous)
        gameSession.initializeSession()
    }

    private func assembleViewHierarchy() {
        view.layer.insertSublayer(gradientBackdrop, at: 0)

        view.addSubview(navigationBar)
        navigationBar.addSubview(retreatButton)
        navigationBar.addSubview(modeTitleLabel)

        view.addSubview(scoreContainerView)
        scoreContainerView.addSubview(scoreIconView)
        scoreContainerView.addSubview(scoreValueLabel)

        view.addSubview(instructionLabel)
        view.addSubview(gameAreaContainer)

        gameAreaContainer.addSubview(creaturesColumn)
        gameAreaContainer.addSubview(nourishmentsColumn)
        gameAreaContainer.addSubview(linkageCanvas)

        view.addSubview(verifyButton)
    }

    private func establishLayoutConstraints() {
        let safeArea = view.safeAreaLayoutGuide

        let cardWidth = CanvasDimensions.adaptiveValue(compact: 70, regular: 80, expanded: 90)
        let foodCardWidth = CanvasDimensions.adaptiveValue(compact: 90, regular: 100, expanded: 110)

        NSLayoutConstraint.activate([
            navigationBar.topAnchor.constraint(equalTo: view.topAnchor),
            navigationBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            navigationBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            navigationBar.bottomAnchor.constraint(equalTo: safeArea.topAnchor, constant: 50),

            retreatButton.leadingAnchor.constraint(equalTo: navigationBar.leadingAnchor, constant: DimensionalMetrics.commodiousSpacing),
            retreatButton.bottomAnchor.constraint(equalTo: navigationBar.bottomAnchor, constant: -DimensionalMetrics.regularSpacing),
            retreatButton.widthAnchor.constraint(equalToConstant: 44),
            retreatButton.heightAnchor.constraint(equalToConstant: 44),

            modeTitleLabel.centerXAnchor.constraint(equalTo: navigationBar.centerXAnchor),
            modeTitleLabel.centerYAnchor.constraint(equalTo: retreatButton.centerYAnchor),

            scoreContainerView.topAnchor.constraint(equalTo: navigationBar.bottomAnchor, constant: DimensionalMetrics.commodiousSpacing),
            scoreContainerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            scoreContainerView.widthAnchor.constraint(equalToConstant: 120),
            scoreContainerView.heightAnchor.constraint(equalToConstant: 50),

            scoreIconView.leadingAnchor.constraint(equalTo: scoreContainerView.leadingAnchor, constant: DimensionalMetrics.regularSpacing),
            scoreIconView.centerYAnchor.constraint(equalTo: scoreContainerView.centerYAnchor),
            scoreIconView.widthAnchor.constraint(equalToConstant: 28),
            scoreIconView.heightAnchor.constraint(equalToConstant: 28),

            scoreValueLabel.leadingAnchor.constraint(equalTo: scoreIconView.trailingAnchor, constant: DimensionalMetrics.compactSpacing),
            scoreValueLabel.trailingAnchor.constraint(equalTo: scoreContainerView.trailingAnchor, constant: -DimensionalMetrics.regularSpacing),
            scoreValueLabel.centerYAnchor.constraint(equalTo: scoreContainerView.centerYAnchor),

            instructionLabel.topAnchor.constraint(equalTo: scoreContainerView.bottomAnchor, constant: DimensionalMetrics.regularSpacing),
            instructionLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: DimensionalMetrics.commodiousSpacing),
            instructionLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -DimensionalMetrics.commodiousSpacing),

            gameAreaContainer.topAnchor.constraint(equalTo: instructionLabel.bottomAnchor, constant: DimensionalMetrics.commodiousSpacing),
            gameAreaContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: DimensionalMetrics.commodiousSpacing),
            gameAreaContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -DimensionalMetrics.commodiousSpacing),
            gameAreaContainer.bottomAnchor.constraint(equalTo: verifyButton.topAnchor, constant: -DimensionalMetrics.commodiousSpacing),

            creaturesColumn.leadingAnchor.constraint(equalTo: gameAreaContainer.leadingAnchor),
            creaturesColumn.topAnchor.constraint(equalTo: gameAreaContainer.topAnchor),
            creaturesColumn.bottomAnchor.constraint(equalTo: gameAreaContainer.bottomAnchor),
            creaturesColumn.widthAnchor.constraint(equalToConstant: cardWidth),

            nourishmentsColumn.trailingAnchor.constraint(equalTo: gameAreaContainer.trailingAnchor),
            nourishmentsColumn.topAnchor.constraint(equalTo: gameAreaContainer.topAnchor),
            nourishmentsColumn.bottomAnchor.constraint(equalTo: gameAreaContainer.bottomAnchor),
            nourishmentsColumn.widthAnchor.constraint(equalToConstant: foodCardWidth),

            linkageCanvas.topAnchor.constraint(equalTo: gameAreaContainer.topAnchor),
            linkageCanvas.leadingAnchor.constraint(equalTo: gameAreaContainer.leadingAnchor),
            linkageCanvas.trailingAnchor.constraint(equalTo: gameAreaContainer.trailingAnchor),
            linkageCanvas.bottomAnchor.constraint(equalTo: gameAreaContainer.bottomAnchor),

            verifyButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: DimensionalMetrics.generousSpacing),
            verifyButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -DimensionalMetrics.generousSpacing),
            verifyButton.bottomAnchor.constraint(equalTo: safeArea.bottomAnchor, constant: -DimensionalMetrics.commodiousSpacing),
            verifyButton.heightAnchor.constraint(equalToConstant: DimensionalMetrics.prominentButton)
        ])

        // Set card sizes - 5 animals for better display on all devices
        for _ in 0..<5 {
            let creatureCard = CreaturePortraitCard()
            creatureCard.translatesAutoresizingMaskIntoConstraints = false

            let nourishmentCard = NourishmentWordCard()
            nourishmentCard.translatesAutoresizingMaskIntoConstraints = false

            creaturesColumn.addArrangedSubview(creatureCard)
            nourishmentsColumn.addArrangedSubview(nourishmentCard)

            creatureCards.append(creatureCard)
            nourishmentCards.append(nourishmentCard)
        }
    }

    private func configureInteractions() {
        retreatButton.addTarget(self, action: #selector(retreatActivated), for: .touchUpInside)
        verifyButton.addTarget(self, action: #selector(verifyActivated), for: .touchUpInside)

        linkageCanvas.delegate = self
    }

    // MARK: - Game Logic

    private func populateGameBoard() {
        // Populate creature cards
        for (index, creature) in gameSession.selectedCreatures.enumerated() {
            creatureCards[index].configureWithCreature(creature, atIndex: index)
        }

        // Populate nourishment cards
        for (index, nourishment) in gameSession.availableNourishments.enumerated() {
            let color = ChromaticPalette.linkageHues[index % ChromaticPalette.linkageHues.count]
            nourishmentCards[index].configureWithNourishment(nourishment, atIndex: index, color: color)
        }

        // Configure canvas
        linkageCanvas.configureWithCards(creatures: creatureCards, nourishments: nourishmentCards)

        updateScoreDisplay()
        updateVerifyButtonState()
    }

    private func updateScoreDisplay() {
        scoreValueLabel.text = "\(gameSession.accumulatedScore)"
    }

    private func updateVerifyButtonState() {
        let allConnected = linkageCanvas.getConnectionCount() == 5
        verifyButton.isEnabled = allConnected
        verifyButton.alpha = allConnected ? 1.0 : 0.5
    }

    private func verifyAllConnections() {
        let connections = linkageCanvas.getAllConnections()
        var allCorrect = true

        for connection in connections {
            guard let creature = connection.creatureCard.creature,
                  let nourishment = connection.nourishmentCard.nourishment else { continue }

            // In Challenge Mode, check if the connection matches the expected food
            if let expectedFood = gameSession.expectedConnections[creature] {
                if nourishment == expectedFood {
                    linkageCanvas.animateSuccessForConnection(creature: connection.creatureCard, nourishment: connection.nourishmentCard)
                } else {
                    allCorrect = false
                    linkageCanvas.animateFailureForConnection(creature: connection.creatureCard, nourishment: connection.nourishmentCard)
                }
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            if allCorrect {
                self.handleRoundSuccess()
            } else {
                self.handleRoundFailure()
            }
        }
    }

    private func handleRoundSuccess() {
        gameSession.accumulatedScore += 5
        updateScoreDisplay()

        PersistenceVault.sharedVault.incrementMatchCount(by: 5)

        // Celebrate briefly, then start new round
        let dialogue = TriumphDefeatDialogue()
        dialogue.configureDialogue(
            headline: "Correct!",
            narrative: "+5 Points\nGet ready for the next round!",
            emblemSystemName: "checkmark.circle.fill",
            actions: [
                DialogueActionItem(inscription: "Continue", aesthetics: .verdantPrimary) { [weak self] in
                    self?.startNewRound()
                }
            ]
        )
        dialogue.manifestWithAnimation(in: view)
    }

    private func handleRoundFailure() {
        // Game Over
        PersistenceVault.sharedVault.preserveApexScore(gameSession.accumulatedScore, forVariant: .arduous)
        PersistenceVault.sharedVault.incrementGamesPlayed()

        let dialogue = TriumphDefeatDialogue()
        dialogue.configureDefeatDialogue(
            score: gameSession.accumulatedScore,
            retryHandler: { [weak self] in
                self?.restartGame()
            },
            exitHandler: { [weak self] in
                self?.dismiss(animated: true)
            }
        )
        dialogue.manifestWithAnimation(in: view)
    }

    private func startNewRound() {
        // Reset connections but keep score
        linkageCanvas.clearAllConnections()
        gameSession.initializeSession()
        populateGameBoard()

        // Animate new cards
        animateCardsEntrance()
    }

    private func restartGame() {
        gameSession.resetSession()
        linkageCanvas.clearAllConnections()
        populateGameBoard()
        animateCardsEntrance()
    }

    private func animateCardsEntrance() {
        for (index, card) in creatureCards.enumerated() {
            card.alpha = 0
            card.transform = CGAffineTransform(translationX: -50, y: 0)

            UIView.animate(withDuration: 0.4, delay: Double(index) * 0.05, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.5) {
                card.alpha = 1
                card.transform = .identity
            }
        }

        for (index, card) in nourishmentCards.enumerated() {
            card.alpha = 0
            card.transform = CGAffineTransform(translationX: 50, y: 0)

            UIView.animate(withDuration: 0.4, delay: Double(index) * 0.05, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.5) {
                card.alpha = 1
                card.transform = .identity
            }
        }
    }

    // MARK: - Actions

    @objc private func retreatActivated() {
        let dialogue = ElegantDialogueView()
        dialogue.configureDialogue(
            headline: "Leave Game?",
            narrative: "Your current progress will be lost.",
            emblemSystemName: "exclamationmark.triangle.fill",
            actions: [
                DialogueActionItem(inscription: "Stay", aesthetics: .verdantPrimary, handler: nil),
                DialogueActionItem(inscription: "Leave", aesthetics: .coralQuaternary) { [weak self] in
                    self?.dismiss(animated: true)
                }
            ]
        )
        dialogue.manifestWithAnimation(in: view)
    }

    @objc private func verifyActivated() {
        verifyAllConnections()
    }
}

// MARK: - LinkageCanvasDelegate
extension ArduousChallengeController: LinkageCanvasDelegate {
    func canvasDidEstablishConnection(_ canvas: LinkageCanvasView, creature: CreaturePortraitCard, nourishment: NourishmentWordCard) {
        updateVerifyButtonState()
    }

    func canvasWillBeginDragging(_ canvas: LinkageCanvasView, from creature: CreaturePortraitCard) {
        // Optional: Add haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }

    func canvasDidCancelDragging(_ canvas: LinkageCanvasView) {
        updateVerifyButtonState()
    }
}
