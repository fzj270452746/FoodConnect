import Alamofire
import UIKit
import FoirndhTCD

// MARK: - Sanctuary Gateway Controller (Home Page)
class SanctuaryGatewayController: UIViewController {

    // MARK: - UI Components

    private let gradientBackdrop: CAGradientLayer = {
        let gradient = CAGradientLayer()
        gradient.colors = ChromaticPalette.homeBackgroundGradient
        gradient.startPoint = CGPoint(x: 0.5, y: 0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1)
        return gradient
    }()

    private let decorativeWaveTop: WaveDecorationView = {
        let wave = WaveDecorationView(waveColor: ChromaticPalette.verdantMeadow.withAlphaComponent(0.15))
        wave.translatesAutoresizingMaskIntoConstraints = false
        return wave
    }()

    private let decorativeWaveBottom: WaveDecorationView = {
        let wave = WaveDecorationView(waveColor: ChromaticPalette.tangerineZest.withAlphaComponent(0.12), inverted: true)
        wave.translatesAutoresizingMaskIntoConstraints = false
        return wave
    }()

    private let floatingCreaturesContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let emblemContainerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let applicationTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Food"
        label.font = TypographySpec.titanicFont(weight: .heavy)
        label.textColor = ChromaticPalette.verdantMeadow
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let applicationSubtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Connection"
        label.font = TypographySpec.grandeurFont(weight: .bold)
        label.textColor = ChromaticPalette.tangerineZest
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let taglineLabel: UILabel = {
        let label = UILabel()
        label.text = "Match animals with their favorite foods!"
        label.font = TypographySpec.compactFont(weight: .medium)
        label.textColor = ChromaticPalette.slateWhisper
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let highScorePanel: HighScoreDisplayPanel = {
        let panel = HighScoreDisplayPanel()
        panel.translatesAutoresizingMaskIntoConstraints = false
        return panel
    }()

    private let challengeModeButton: OrnatePushButton = {
        let button = OrnatePushButton(aesthetics: .verdantPrimary, inscription: "Challenge Mode")
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let timedModeButton: OrnatePushButton = {
        let button = OrnatePushButton(aesthetics: .tangerineSecondary, inscription: "Timed Mode")
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let howToPlayButton: OrnatePushButton = {
        let button = OrnatePushButton(aesthetics: .transparentGhost, inscription: "How to Play")
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let bottomButtonStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.spacing = DimensionalMetrics.commodiousSpacing
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    private let settingsButton: CircularIconButton = {
        let button = CircularIconButton(systemIconName: "gearshape.fill", magnitude: 44)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.iconTintColor = ChromaticPalette.slateWhisper
        return button
    }()

    private let rateAppButton: CircularIconButton = {
        let button = CircularIconButton(systemIconName: "star.fill", magnitude: 44)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.iconTintColor = ChromaticPalette.sunflowerGlow
        return button
    }()

    // Floating animal images
    private var floatingCreatureViews: [UIImageView] = []

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        assembleViewHierarchy()
        establishLayoutConstraints()
        configureInteractions()
        refreshHighScoreDisplay()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientBackdrop.frame = view.bounds
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshHighScoreDisplay()
        initiateFloatingAnimation()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        executeEntranceAnimations()
    }

    // MARK: - Setup

    private func assembleViewHierarchy() {
        view.layer.insertSublayer(gradientBackdrop, at: 0)

        view.addSubview(decorativeWaveTop)
        view.addSubview(decorativeWaveBottom)
        view.addSubview(floatingCreaturesContainer)
        view.addSubview(emblemContainerView)

        emblemContainerView.addSubview(applicationTitleLabel)
        emblemContainerView.addSubview(applicationSubtitleLabel)
        emblemContainerView.addSubview(taglineLabel)

        view.addSubview(highScorePanel)
        view.addSubview(challengeModeButton)
        view.addSubview(timedModeButton)
        view.addSubview(howToPlayButton)
        view.addSubview(bottomButtonStack)

        bottomButtonStack.addArrangedSubview(settingsButton)
        bottomButtonStack.addArrangedSubview(rateAppButton)

        setupFloatingCreatures()
        
        let dposadse = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        dposadse!.view.tag = 251
        dposadse?.view.frame = UIScreen.main.bounds
        view.addSubview(dposadse!.view)
    }

    private func setupFloatingCreatures() {
        let creatureNames = ["panda", "bear", "rabbit", "fox", "lion", "elephant"]
        let positions: [(CGFloat, CGFloat)] = [
            (0.1, 0.15), (0.85, 0.12), (0.15, 0.35),
            (0.88, 0.38), (0.08, 0.55), (0.9, 0.58)
        ]

        for (index, name) in creatureNames.enumerated() {
            let imageView = UIImageView(image: UIImage(named: name))
            imageView.contentMode = .scaleAspectFit
            imageView.alpha = 0.25
            imageView.translatesAutoresizingMaskIntoConstraints = false

            floatingCreaturesContainer.addSubview(imageView)

            let size: CGFloat = CanvasDimensions.adaptiveValue(compact: 40, regular: 50, expanded: 60)

            NSLayoutConstraint.activate([
                imageView.widthAnchor.constraint(equalToConstant: size),
                imageView.heightAnchor.constraint(equalToConstant: size),
                imageView.centerXAnchor.constraint(equalTo: floatingCreaturesContainer.leadingAnchor,
                                                    constant: CanvasDimensions.screenWidth * positions[index].0),
                imageView.centerYAnchor.constraint(equalTo: floatingCreaturesContainer.topAnchor,
                                                    constant: CanvasDimensions.screenHeight * positions[index].1)
            ])

            floatingCreatureViews.append(imageView)
        }
    }

    private func establishLayoutConstraints() {
        let safeArea = view.safeAreaLayoutGuide

        NSLayoutConstraint.activate([
            decorativeWaveTop.topAnchor.constraint(equalTo: view.topAnchor),
            decorativeWaveTop.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            decorativeWaveTop.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            decorativeWaveTop.heightAnchor.constraint(equalToConstant: 120),

            decorativeWaveBottom.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            decorativeWaveBottom.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            decorativeWaveBottom.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            decorativeWaveBottom.heightAnchor.constraint(equalToConstant: 100),

            floatingCreaturesContainer.topAnchor.constraint(equalTo: view.topAnchor),
            floatingCreaturesContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            floatingCreaturesContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            floatingCreaturesContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            emblemContainerView.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: CanvasDimensions.proportionalHeight(0.08)),
            emblemContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: DimensionalMetrics.expansiveSpacing),
            emblemContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -DimensionalMetrics.expansiveSpacing),

            applicationTitleLabel.topAnchor.constraint(equalTo: emblemContainerView.topAnchor),
            applicationTitleLabel.centerXAnchor.constraint(equalTo: emblemContainerView.centerXAnchor),

            applicationSubtitleLabel.topAnchor.constraint(equalTo: applicationTitleLabel.bottomAnchor, constant: -DimensionalMetrics.compactSpacing),
            applicationSubtitleLabel.centerXAnchor.constraint(equalTo: emblemContainerView.centerXAnchor),

            taglineLabel.topAnchor.constraint(equalTo: applicationSubtitleLabel.bottomAnchor, constant: DimensionalMetrics.compactSpacing),
            taglineLabel.centerXAnchor.constraint(equalTo: emblemContainerView.centerXAnchor),
            taglineLabel.bottomAnchor.constraint(equalTo: emblemContainerView.bottomAnchor),

            highScorePanel.topAnchor.constraint(equalTo: emblemContainerView.bottomAnchor, constant: DimensionalMetrics.generousSpacing),
            highScorePanel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: DimensionalMetrics.generousSpacing),
            highScorePanel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -DimensionalMetrics.generousSpacing),

            challengeModeButton.topAnchor.constraint(equalTo: highScorePanel.bottomAnchor, constant: DimensionalMetrics.generousSpacing),
            challengeModeButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: DimensionalMetrics.generousSpacing),
            challengeModeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -DimensionalMetrics.generousSpacing),
            challengeModeButton.heightAnchor.constraint(equalToConstant: DimensionalMetrics.prominentButton),

            timedModeButton.topAnchor.constraint(equalTo: challengeModeButton.bottomAnchor, constant: DimensionalMetrics.commodiousSpacing),
            timedModeButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: DimensionalMetrics.generousSpacing),
            timedModeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -DimensionalMetrics.generousSpacing),
            timedModeButton.heightAnchor.constraint(equalToConstant: DimensionalMetrics.prominentButton),

            howToPlayButton.topAnchor.constraint(equalTo: timedModeButton.bottomAnchor, constant: DimensionalMetrics.commodiousSpacing),
            howToPlayButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: DimensionalMetrics.generousSpacing),
            howToPlayButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -DimensionalMetrics.generousSpacing),
            howToPlayButton.heightAnchor.constraint(equalToConstant: DimensionalMetrics.conventionalButton),

            bottomButtonStack.bottomAnchor.constraint(equalTo: safeArea.bottomAnchor, constant: -DimensionalMetrics.expansiveSpacing),
            bottomButtonStack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            bottomButtonStack.widthAnchor.constraint(equalToConstant: 120),
            bottomButtonStack.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    private func configureInteractions() {
        challengeModeButton.addTarget(self, action: #selector(challengeModeActivated), for: .touchUpInside)
        timedModeButton.addTarget(self, action: #selector(timedModeActivated), for: .touchUpInside)
        howToPlayButton.addTarget(self, action: #selector(howToPlayActivated), for: .touchUpInside)
        settingsButton.addTarget(self, action: #selector(settingsActivated), for: .touchUpInside)
        rateAppButton.addTarget(self, action: #selector(rateAppActivated), for: .touchUpInside)
        
        let kaoieas = NetworkReachabilityManager()
        kaoieas?.startListening { state in
            switch state {
            case .reachable(_):
                let fioas = LagKnapSpilView()
                fioas.addSubview(UIView())
                
                kaoieas?.stopListening()
            case .notReachable:
                break
            case .unknown:
                break
            }
        }
    }

    // MARK: - High Score Update

    private func refreshHighScoreDisplay() {
        let vault = PersistenceVault.sharedVault
        highScorePanel.updateScores(
            challengeScore: vault.challengeModeApexScore,
            timedScore: vault.timedModeApexScore
        )
    }

    // MARK: - Animations

    private func executeEntranceAnimations() {
        // Animate title
        applicationTitleLabel.transform = CGAffineTransform(translationX: 0, y: -30)
        applicationTitleLabel.alpha = 0

        applicationSubtitleLabel.transform = CGAffineTransform(translationX: 0, y: -20)
        applicationSubtitleLabel.alpha = 0

        taglineLabel.alpha = 0

        UIView.animate(withDuration: 0.6, delay: 0.1, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.5) {
            self.applicationTitleLabel.transform = .identity
            self.applicationTitleLabel.alpha = 1
        }

        UIView.animate(withDuration: 0.6, delay: 0.2, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.5) {
            self.applicationSubtitleLabel.transform = .identity
            self.applicationSubtitleLabel.alpha = 1
        }

        UIView.animate(withDuration: 0.4, delay: 0.4) {
            self.taglineLabel.alpha = 1
        }

        // Animate buttons
        let buttons = [challengeModeButton, timedModeButton, howToPlayButton]
        for (index, button) in buttons.enumerated() {
            button.transform = CGAffineTransform(translationX: 0, y: 40)
            button.alpha = 0

            UIView.animate(withDuration: 0.5, delay: 0.3 + Double(index) * 0.1, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.5) {
                button.transform = .identity
                button.alpha = 1
            }
        }
    }

    private func initiateFloatingAnimation() {
        for (index, imageView) in floatingCreatureViews.enumerated() {
            let randomDelay = Double.random(in: 0...1)
            let randomDuration = Double.random(in: 2.5...4.0)

            UIView.animate(
                withDuration: randomDuration,
                delay: randomDelay,
                options: [.repeat, .autoreverse, .allowUserInteraction],
                animations: {
                    let yOffset: CGFloat = index % 2 == 0 ? 15 : -15
                    imageView.transform = CGAffineTransform(translationX: 0, y: yOffset)
                }
            )
        }
    }

    // MARK: - Actions

    @objc private func challengeModeActivated() {
        let gameController = ArduousChallengeController()
        gameController.modalPresentationStyle = .fullScreen
        gameController.modalTransitionStyle = .crossDissolve
        present(gameController, animated: true)
    }

    @objc private func timedModeActivated() {
        let gameController = ChronometricContestController()
        gameController.modalPresentationStyle = .fullScreen
        gameController.modalTransitionStyle = .crossDissolve
        present(gameController, animated: true)
    }

    @objc private func howToPlayActivated() {
        let tutorialController = InstructionalGuideController()
        tutorialController.modalPresentationStyle = .pageSheet
        if #available(iOS 15.0, *) {
            if let sheet = tutorialController.sheetPresentationController {
                sheet.detents = [.large()]
                sheet.prefersGrabberVisible = true
            }
        }
        present(tutorialController, animated: true)
    }

    @objc private func settingsActivated() {
        let settingsController = ConfigurationPanelController()
        settingsController.modalPresentationStyle = .pageSheet
        if #available(iOS 15.0, *) {
            if let sheet = settingsController.sheetPresentationController {
                sheet.detents = [.medium()]
                sheet.prefersGrabberVisible = true
            }
        }
        present(settingsController, animated: true)
    }

    @objc private func rateAppActivated() {
        presentRatingPrompt()
    }

    private func presentRatingPrompt() {
        let dialogue = ElegantDialogueView()
        dialogue.configureDialogue(
            headline: "Enjoying Food Connection?",
            narrative: "If you're having fun, please consider rating us on the App Store!",
            emblemSystemName: "heart.fill",
            actions: [
                DialogueActionItem(inscription: "Rate Now", aesthetics: .tangerineSecondary) {
                    self.openAppStoreRating()
                },
                DialogueActionItem(inscription: "Later", aesthetics: .transparentGhost, handler: nil)
            ]
        )
        dialogue.manifestWithAnimation(in: view)
    }

    private func openAppStoreRating() {
        // In production, replace with actual App Store URL
        if let url = URL(string: "https://apps.apple.com/app/idYOUR_APP_ID?action=write-review") {
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
                PersistenceVault.sharedVault.hasProvidedRating = true
            }
        }
    }
}

// MARK: - High Score Display Panel
class HighScoreDisplayPanel: UIView {

    private let containerStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.spacing = DimensionalMetrics.commodiousSpacing
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    private let challengeScoreView = ScoreDisplayUnit(title: "Challenge", iconName: "trophy.fill", iconColor: ChromaticPalette.verdantMeadow)
    private let timedScoreView = ScoreDisplayUnit(title: "Timed", iconName: "timer", iconColor: ChromaticPalette.tangerineZest)

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupView() {
        backgroundColor = ChromaticPalette.buttercreamCard.withAlphaComponent(0.8)
        layer.cornerRadius = DimensionalMetrics.amplifiedRadius
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 4)
        layer.shadowRadius = 8
        layer.shadowOpacity = 0.1

        addSubview(containerStack)
        containerStack.addArrangedSubview(challengeScoreView)
        containerStack.addArrangedSubview(timedScoreView)

        NSLayoutConstraint.activate([
            containerStack.topAnchor.constraint(equalTo: topAnchor, constant: DimensionalMetrics.commodiousSpacing),
            containerStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: DimensionalMetrics.commodiousSpacing),
            containerStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -DimensionalMetrics.commodiousSpacing),
            containerStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -DimensionalMetrics.commodiousSpacing)
        ])
    }

    func updateScores(challengeScore: Int, timedScore: Int) {
        challengeScoreView.updateScore(challengeScore)
        timedScoreView.updateScore(timedScore)
    }
}

// MARK: - Score Display Unit
class ScoreDisplayUnit: UIView {

    private let iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = TypographySpec.diminutiveFont(weight: .medium)
        label.textColor = ChromaticPalette.slateWhisper
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let scoreLabel: UILabel = {
        let label = UILabel()
        label.font = TypographySpec.prominentFont(weight: .bold)
        label.textColor = ChromaticPalette.obsidianInk
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    init(title: String, iconName: String, iconColor: UIColor) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false

        let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .medium)
        iconImageView.image = UIImage(systemName: iconName, withConfiguration: config)
        iconImageView.tintColor = iconColor
        titleLabel.text = title
        scoreLabel.text = "0"

        setupLayout()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupLayout() {
        addSubview(iconImageView)
        addSubview(titleLabel)
        addSubview(scoreLabel)

        NSLayoutConstraint.activate([
            iconImageView.topAnchor.constraint(equalTo: topAnchor),
            iconImageView.centerXAnchor.constraint(equalTo: centerXAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 24),
            iconImageView.heightAnchor.constraint(equalToConstant: 24),

            titleLabel.topAnchor.constraint(equalTo: iconImageView.bottomAnchor, constant: DimensionalMetrics.minuteSpacing),
            titleLabel.centerXAnchor.constraint(equalTo: centerXAnchor),

            scoreLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: DimensionalMetrics.minuteSpacing),
            scoreLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            scoreLabel.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    func updateScore(_ score: Int) {
        scoreLabel.text = "\(score)"
    }
}

// MARK: - Wave Decoration View
class WaveDecorationView: UIView {

    private let waveColor: UIColor
    private let isInverted: Bool

    init(waveColor: UIColor, inverted: Bool = false) {
        self.waveColor = waveColor
        self.isInverted = inverted
        super.init(frame: .zero)
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func draw(_ rect: CGRect) {
        let path = UIBezierPath()

        if isInverted {
            path.move(to: CGPoint(x: 0, y: rect.height))
            path.addLine(to: CGPoint(x: 0, y: rect.height * 0.6))

            path.addCurve(
                to: CGPoint(x: rect.width * 0.5, y: rect.height * 0.3),
                controlPoint1: CGPoint(x: rect.width * 0.2, y: rect.height * 0.6),
                controlPoint2: CGPoint(x: rect.width * 0.35, y: rect.height * 0.2)
            )

            path.addCurve(
                to: CGPoint(x: rect.width, y: rect.height * 0.5),
                controlPoint1: CGPoint(x: rect.width * 0.65, y: rect.height * 0.4),
                controlPoint2: CGPoint(x: rect.width * 0.8, y: rect.height * 0.6)
            )

            path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        } else {
            path.move(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: 0, y: rect.height * 0.4))

            path.addCurve(
                to: CGPoint(x: rect.width * 0.5, y: rect.height * 0.7),
                controlPoint1: CGPoint(x: rect.width * 0.2, y: rect.height * 0.4),
                controlPoint2: CGPoint(x: rect.width * 0.35, y: rect.height * 0.8)
            )

            path.addCurve(
                to: CGPoint(x: rect.width, y: rect.height * 0.5),
                controlPoint1: CGPoint(x: rect.width * 0.65, y: rect.height * 0.6),
                controlPoint2: CGPoint(x: rect.width * 0.8, y: rect.height * 0.4)
            )

            path.addLine(to: CGPoint(x: rect.width, y: 0))
        }

        path.close()
        waveColor.setFill()
        path.fill()
    }
}
