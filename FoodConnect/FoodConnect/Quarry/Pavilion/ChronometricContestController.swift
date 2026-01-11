//
//  ChronometricContestController.swift
//  FoodConnect
//
//  Timed Mode game view controller
//

import UIKit

// MARK: - Chronometric Contest Controller (Timed Mode)
class ChronometricContestController: UIViewController {

    // MARK: - Properties
    private var gameSession: GameSessionData!
    private var creatureCards: [CreaturePortraitCard] = []
    private var nourishmentCards: [NourishmentWordCard] = []
    private var countdownTimer: Timer?
    private var remainingTime: Int = 60
    private var validatedCreatures: Set<Int> = []

    // MARK: - UI Components

    private let gradientBackdrop: CAGradientLayer = {
        let gradient = CAGradientLayer()
        gradient.colors = [
            UIColor(hex: "#FFF3E0").cgColor,
            UIColor(hex: "#FFE0B2").cgColor
        ]
        gradient.startPoint = CGPoint(x: 0.5, y: 0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1)
        return gradient
    }()

    private let navigationBar: UIView = {
        let view = UIView()
        view.backgroundColor = ChromaticPalette.tangerineZest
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
        label.text = "Timed Mode"
        label.font = TypographySpec.enlargedFont(weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let statsContainerView: UIView = {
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

    private let timerContainerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let timerIconView: UIImageView = {
        let imageView = UIImageView()
        let config = UIImage.SymbolConfiguration(pointSize: 22, weight: .medium)
        imageView.image = UIImage(systemName: "timer", withConfiguration: config)
        imageView.tintColor = ChromaticPalette.tangerineZest
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let timerValueLabel: UILabel = {
        let label = UILabel()
        label.text = "60"
        label.font = TypographySpec.timerDisplayFont
        label.textColor = ChromaticPalette.tangerineZest
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let separatorView: UIView = {
        let view = UIView()
        view.backgroundColor = ChromaticPalette.slateWhisper.withAlphaComponent(0.3)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let scoreContainerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let scoreIconView: UIImageView = {
        let imageView = UIImageView()
        let config = UIImage.SymbolConfiguration(pointSize: 22, weight: .medium)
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
        label.text = "Connect animals to ANY food they can eat!"
        label.font = TypographySpec.compactFont(weight: .medium)
        label.textColor = ChromaticPalette.slateWhisper
        label.textAlignment = .center
        label.numberOfLines = 2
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

    private let progressIndicator: UIProgressView = {
        let progress = UIProgressView(progressViewStyle: .bar)
        progress.progressTintColor = ChromaticPalette.tangerineZest
        progress.trackTintColor = ChromaticPalette.slateWhisper.withAlphaComponent(0.2)
        progress.layer.cornerRadius = 4
        progress.clipsToBounds = true
        progress.translatesAutoresizingMaskIntoConstraints = false
        return progress
    }()

    private let feedbackLabel: UILabel = {
        let label = UILabel()
        label.font = TypographySpec.enlargedFont(weight: .bold)
        label.textAlignment = .center
        label.alpha = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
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

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        commenceCountdown()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        countdownTimer?.invalidate()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientBackdrop.frame = view.bounds
    }

    // MARK: - Setup

    private func initializeGameSession() {
        gameSession = GameSessionData(variant: .chronometric)
        gameSession.initializeSession()
        remainingTime = 60
    }

    private func assembleViewHierarchy() {
        view.layer.insertSublayer(gradientBackdrop, at: 0)

        view.addSubview(navigationBar)
        navigationBar.addSubview(retreatButton)
        navigationBar.addSubview(modeTitleLabel)

        view.addSubview(statsContainerView)
        statsContainerView.addSubview(timerContainerView)
        statsContainerView.addSubview(separatorView)
        statsContainerView.addSubview(scoreContainerView)

        timerContainerView.addSubview(timerIconView)
        timerContainerView.addSubview(timerValueLabel)
        scoreContainerView.addSubview(scoreIconView)
        scoreContainerView.addSubview(scoreValueLabel)

        view.addSubview(progressIndicator)
        view.addSubview(instructionLabel)
        view.addSubview(gameAreaContainer)
        view.addSubview(feedbackLabel)

        gameAreaContainer.addSubview(creaturesColumn)
        gameAreaContainer.addSubview(nourishmentsColumn)
        gameAreaContainer.addSubview(linkageCanvas)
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

            statsContainerView.topAnchor.constraint(equalTo: navigationBar.bottomAnchor, constant: DimensionalMetrics.commodiousSpacing),
            statsContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: DimensionalMetrics.generousSpacing),
            statsContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -DimensionalMetrics.generousSpacing),
            statsContainerView.heightAnchor.constraint(equalToConstant: 60),

            timerContainerView.leadingAnchor.constraint(equalTo: statsContainerView.leadingAnchor),
            timerContainerView.topAnchor.constraint(equalTo: statsContainerView.topAnchor),
            timerContainerView.bottomAnchor.constraint(equalTo: statsContainerView.bottomAnchor),
            timerContainerView.widthAnchor.constraint(equalTo: statsContainerView.widthAnchor, multiplier: 0.48),

            separatorView.centerXAnchor.constraint(equalTo: statsContainerView.centerXAnchor),
            separatorView.topAnchor.constraint(equalTo: statsContainerView.topAnchor, constant: DimensionalMetrics.regularSpacing),
            separatorView.bottomAnchor.constraint(equalTo: statsContainerView.bottomAnchor, constant: -DimensionalMetrics.regularSpacing),
            separatorView.widthAnchor.constraint(equalToConstant: 1),

            scoreContainerView.trailingAnchor.constraint(equalTo: statsContainerView.trailingAnchor),
            scoreContainerView.topAnchor.constraint(equalTo: statsContainerView.topAnchor),
            scoreContainerView.bottomAnchor.constraint(equalTo: statsContainerView.bottomAnchor),
            scoreContainerView.widthAnchor.constraint(equalTo: statsContainerView.widthAnchor, multiplier: 0.48),

            timerIconView.leadingAnchor.constraint(equalTo: timerContainerView.leadingAnchor, constant: DimensionalMetrics.commodiousSpacing),
            timerIconView.centerYAnchor.constraint(equalTo: timerContainerView.centerYAnchor),
            timerIconView.widthAnchor.constraint(equalToConstant: 26),
            timerIconView.heightAnchor.constraint(equalToConstant: 26),

            timerValueLabel.leadingAnchor.constraint(equalTo: timerIconView.trailingAnchor, constant: DimensionalMetrics.compactSpacing),
            timerValueLabel.centerYAnchor.constraint(equalTo: timerContainerView.centerYAnchor),

            scoreIconView.leadingAnchor.constraint(equalTo: scoreContainerView.leadingAnchor, constant: DimensionalMetrics.commodiousSpacing),
            scoreIconView.centerYAnchor.constraint(equalTo: scoreContainerView.centerYAnchor),
            scoreIconView.widthAnchor.constraint(equalToConstant: 26),
            scoreIconView.heightAnchor.constraint(equalToConstant: 26),

            scoreValueLabel.leadingAnchor.constraint(equalTo: scoreIconView.trailingAnchor, constant: DimensionalMetrics.compactSpacing),
            scoreValueLabel.centerYAnchor.constraint(equalTo: scoreContainerView.centerYAnchor),

            progressIndicator.topAnchor.constraint(equalTo: statsContainerView.bottomAnchor, constant: DimensionalMetrics.regularSpacing),
            progressIndicator.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: DimensionalMetrics.generousSpacing),
            progressIndicator.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -DimensionalMetrics.generousSpacing),
            progressIndicator.heightAnchor.constraint(equalToConstant: 8),

            instructionLabel.topAnchor.constraint(equalTo: progressIndicator.bottomAnchor, constant: DimensionalMetrics.regularSpacing),
            instructionLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: DimensionalMetrics.commodiousSpacing),
            instructionLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -DimensionalMetrics.commodiousSpacing),

            feedbackLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            feedbackLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),

            gameAreaContainer.topAnchor.constraint(equalTo: instructionLabel.bottomAnchor, constant: DimensionalMetrics.commodiousSpacing),
            gameAreaContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: DimensionalMetrics.commodiousSpacing),
            gameAreaContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -DimensionalMetrics.commodiousSpacing),
            gameAreaContainer.bottomAnchor.constraint(equalTo: safeArea.bottomAnchor, constant: -DimensionalMetrics.commodiousSpacing),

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
            linkageCanvas.bottomAnchor.constraint(equalTo: gameAreaContainer.bottomAnchor)
        ])

        // Create cards - 5 animals for better display on all devices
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
        linkageCanvas.delegate = self
    }

    // MARK: - Game Logic

    private func populateGameBoard() {
        validatedCreatures.removeAll()

        // Populate creature cards
        for (index, creature) in gameSession.selectedCreatures.enumerated() {
            creatureCards[index].configureWithCreature(creature, atIndex: index)
            creatureCards[index].resetToInitialState()
        }

        // Populate nourishment cards with limited set for display
        let displayedFoods = Array(gameSession.availableNourishments.prefix(5))
        for (index, nourishment) in displayedFoods.enumerated() {
            let color = ChromaticPalette.linkageHues[index % ChromaticPalette.linkageHues.count]
            nourishmentCards[index].configureWithNourishment(nourishment, atIndex: index, color: color)
            nourishmentCards[index].resetToInitialState()
        }

        linkageCanvas.configureWithCards(creatures: creatureCards, nourishments: nourishmentCards)
        updateScoreDisplay()
        updateProgressBar()
    }

    private func updateScoreDisplay() {
        scoreValueLabel.text = "\(gameSession.accumulatedScore)"
    }

    private func updateTimerDisplay() {
        timerValueLabel.text = "\(remainingTime)"

        // Change color when time is low
        if remainingTime <= 10 {
            timerValueLabel.textColor = ChromaticPalette.crimsonDefeat
            timerIconView.tintColor = ChromaticPalette.crimsonDefeat

            // Pulse animation
            if remainingTime <= 5 {
                UIView.animate(withDuration: 0.15, animations: {
                    self.timerValueLabel.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
                }) { _ in
                    UIView.animate(withDuration: 0.15) {
                        self.timerValueLabel.transform = .identity
                    }
                }
            }
        }
    }

    private func updateProgressBar() {
        let progress = Float(remainingTime) / 60.0
        progressIndicator.setProgress(progress, animated: true)

        if remainingTime <= 10 {
            progressIndicator.progressTintColor = ChromaticPalette.crimsonDefeat
        } else if remainingTime <= 20 {
            progressIndicator.progressTintColor = ChromaticPalette.amberCaution
        }
    }

    // MARK: - Timer

    private func commenceCountdown() {
        remainingTime = 60
        updateTimerDisplay()
        updateProgressBar()

        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.timerTicked()
        }
    }

    private func timerTicked() {
        remainingTime -= 1
        updateTimerDisplay()
        updateProgressBar()

        if remainingTime <= 0 {
            countdownTimer?.invalidate()
            concludeGame()
        }
    }

    // MARK: - Connection Validation

    private func validateConnection(creature: CreaturePortraitCard, nourishment: NourishmentWordCard) {
        guard let creatureData = creature.creature,
              let nourishmentData = nourishment.nourishment else { return }

        let isValid = BestiaryRepository.sharedInstance.validateTimedConnection(creature: creatureData, nourishment: nourishmentData)

        if isValid {
            // Correct connection
            gameSession.accumulatedScore += 10
            linkageCanvas.animateSuccessForConnection(creature: creature, nourishment: nourishment)
            validatedCreatures.insert(creature.cardIndex)

            PersistenceVault.sharedVault.incrementMatchCount()

            showFeedback(text: "+10", color: ChromaticPalette.emeraldVictory)

            // Check if all creatures are connected (round complete)
            if validatedCreatures.count >= 5 {
                startNewRound()
            }
        } else {
            // Wrong connection
            gameSession.accumulatedScore = max(0, gameSession.accumulatedScore - 5)
            linkageCanvas.animateFailureForConnection(creature: creature, nourishment: nourishment)

            showFeedback(text: "-5", color: ChromaticPalette.crimsonDefeat)
        }

        updateScoreDisplay()
    }

    private func showFeedback(text: String, color: UIColor) {
        feedbackLabel.text = text
        feedbackLabel.textColor = color
        feedbackLabel.alpha = 1
        feedbackLabel.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)

        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.5) {
            self.feedbackLabel.transform = CGAffineTransform(scaleX: 1.5, y: 1.5)
        }

        UIView.animate(withDuration: 0.3, delay: 0.5) {
            self.feedbackLabel.alpha = 0
            self.feedbackLabel.transform = CGAffineTransform(scaleX: 2.0, y: 2.0)
        }
    }

    private func startNewRound() {
        // Quick transition to new round
        linkageCanvas.clearAllConnections()
        gameSession.initializeSession()
        populateGameBoard()

        // Brief celebration
        showFeedback(text: "Round Complete!", color: ChromaticPalette.verdantMeadow)
    }

    private func concludeGame() {
        let previousHighScore = PersistenceVault.sharedVault.timedModeApexScore
        PersistenceVault.sharedVault.preserveApexScore(gameSession.accumulatedScore, forVariant: .chronometric)
        PersistenceVault.sharedVault.incrementGamesPlayed()

        let dialogue = TriumphDefeatDialogue()
        dialogue.configureTimeUpDialogue(
            score: gameSession.accumulatedScore,
            highScore: previousHighScore,
            retryHandler: { [weak self] in
                self?.restartGame()
            },
            exitHandler: { [weak self] in
                self?.dismiss(animated: true)
            }
        )
        dialogue.manifestWithAnimation(in: view)
    }

    private func restartGame() {
        countdownTimer?.invalidate()

        gameSession.resetSession()
        linkageCanvas.clearAllConnections()
        populateGameBoard()

        remainingTime = 60
        timerValueLabel.textColor = ChromaticPalette.tangerineZest
        timerIconView.tintColor = ChromaticPalette.tangerineZest
        progressIndicator.progressTintColor = ChromaticPalette.tangerineZest

        commenceCountdown()
    }

    // MARK: - Actions

    @objc private func retreatActivated() {
        countdownTimer?.invalidate()

        let dialogue = ElegantDialogueView()
        dialogue.configureDialogue(
            headline: "Leave Game?",
            narrative: "Your current score: \(gameSession.accumulatedScore)",
            emblemSystemName: "exclamationmark.triangle.fill",
            actions: [
                DialogueActionItem(inscription: "Continue", aesthetics: .tangerineSecondary) { [weak self] in
                    self?.commenceCountdown()
                },
                DialogueActionItem(inscription: "Leave", aesthetics: .coralQuaternary) { [weak self] in
                    self?.dismiss(animated: true)
                }
            ]
        )
        dialogue.manifestWithAnimation(in: view)
    }
}

// MARK: - LinkageCanvasDelegate
extension ChronometricContestController: LinkageCanvasDelegate {
    func canvasDidEstablishConnection(_ canvas: LinkageCanvasView, creature: CreaturePortraitCard, nourishment: NourishmentWordCard) {
        validateConnection(creature: creature, nourishment: nourishment)
    }

    func canvasWillBeginDragging(_ canvas: LinkageCanvasView, from creature: CreaturePortraitCard) {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }

    func canvasDidCancelDragging(_ canvas: LinkageCanvasView) {
        // No action needed
    }
}
