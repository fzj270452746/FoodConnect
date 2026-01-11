//
//  CreaturePortraitCard.swift
//  FoodConnect
//
//  Animal card view for the game
//

import UIKit

// MARK: - Connection State
enum LinkageCondition {
    case dormant        // Not connected
    case provisional    // Being dragged
    case established    // Connected
    case validated      // Correct connection
    case invalidated    // Wrong connection
}

// MARK: - Creature Portrait Card
class CreaturePortraitCard: UIView {

    // MARK: - Properties
    private(set) var creature: WildCreature?
    private(set) var linkageCondition: LinkageCondition = .dormant
    var cardIndex: Int = 0

    // Connection point for drawing lines
    var connectionAnchorPoint: CGPoint {
        let cardCenter = center
        return CGPoint(x: cardCenter.x + bounds.width / 2, y: cardCenter.y)
    }

    // MARK: - UI Components
    private let portraitImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let appellationLabel: UILabel = {
        let label = UILabel()
        label.font = TypographySpec.diminutiveFont(weight: .semibold)
        label.textColor = ChromaticPalette.obsidianInk
        label.textAlignment = .center
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.7
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let selectionIndicator: UIView = {
        let view = UIView()
        view.backgroundColor = ChromaticPalette.verdantMeadow.withAlphaComponent(0.2)
        view.layer.cornerRadius = DimensionalMetrics.standardRadius
        view.isHidden = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let connectionDot: UIView = {
        let view = UIView()
        view.backgroundColor = ChromaticPalette.sapphireLink
        view.layer.cornerRadius = 6
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        assembleSubviews()
        applyVisualStyling()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup

    private func assembleSubviews() {
        addSubview(selectionIndicator)
        addSubview(portraitImageView)
        addSubview(appellationLabel)
        addSubview(connectionDot)

        NSLayoutConstraint.activate([
            selectionIndicator.topAnchor.constraint(equalTo: topAnchor),
            selectionIndicator.leadingAnchor.constraint(equalTo: leadingAnchor),
            selectionIndicator.trailingAnchor.constraint(equalTo: trailingAnchor),
            selectionIndicator.bottomAnchor.constraint(equalTo: bottomAnchor),

            portraitImageView.topAnchor.constraint(equalTo: topAnchor, constant: DimensionalMetrics.compactSpacing),
            portraitImageView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: DimensionalMetrics.compactSpacing),
            portraitImageView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -DimensionalMetrics.compactSpacing),
            portraitImageView.heightAnchor.constraint(equalTo: portraitImageView.widthAnchor),

            appellationLabel.topAnchor.constraint(equalTo: portraitImageView.bottomAnchor, constant: DimensionalMetrics.minuteSpacing),
            appellationLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: DimensionalMetrics.minuteSpacing),
            appellationLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -DimensionalMetrics.minuteSpacing),
            appellationLabel.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor, constant: -DimensionalMetrics.minuteSpacing),

            connectionDot.centerYAnchor.constraint(equalTo: centerYAnchor),
            connectionDot.trailingAnchor.constraint(equalTo: trailingAnchor, constant: 6),
            connectionDot.widthAnchor.constraint(equalToConstant: 12),
            connectionDot.heightAnchor.constraint(equalToConstant: 12)
        ])
    }

    private func applyVisualStyling() {
        backgroundColor = ChromaticPalette.buttercreamCard
        layer.cornerRadius = DimensionalMetrics.standardRadius
        layer.borderWidth = DimensionalMetrics.slenderStroke
        layer.borderColor = ChromaticPalette.verdantMeadow.withAlphaComponent(0.3).cgColor

        // Shadow
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.shadowRadius = 4
        layer.shadowOpacity = 0.1
    }

    // MARK: - Configuration

    func configureWithCreature(_ creature: WildCreature, atIndex index: Int) {
        self.creature = creature
        self.cardIndex = index

        portraitImageView.image = UIImage(named: creature.portraitAsset)
        appellationLabel.text = creature.appellation

        updateConnectionDotColor()
    }

    // MARK: - State Management

    func transitionToCondition(_ condition: LinkageCondition, animated: Bool = true) {
        linkageCondition = condition

        let stateChange = {
            switch condition {
            case .dormant:
                self.selectionIndicator.isHidden = true
                self.layer.borderColor = ChromaticPalette.verdantMeadow.withAlphaComponent(0.3).cgColor
                self.layer.borderWidth = DimensionalMetrics.slenderStroke
                self.transform = .identity

            case .provisional:
                self.selectionIndicator.isHidden = false
                self.selectionIndicator.backgroundColor = ChromaticPalette.sapphireLink.withAlphaComponent(0.2)
                self.layer.borderColor = ChromaticPalette.sapphireLink.cgColor
                self.layer.borderWidth = DimensionalMetrics.robustStroke
                self.transform = CGAffineTransform(scaleX: 1.05, y: 1.05)

            case .established:
                self.selectionIndicator.isHidden = false
                self.selectionIndicator.backgroundColor = ChromaticPalette.sapphireLink.withAlphaComponent(0.15)
                self.layer.borderColor = ChromaticPalette.sapphireLink.cgColor
                self.layer.borderWidth = DimensionalMetrics.slenderStroke
                self.transform = .identity

            case .validated:
                self.selectionIndicator.isHidden = false
                self.selectionIndicator.backgroundColor = ChromaticPalette.emeraldVictory.withAlphaComponent(0.2)
                self.layer.borderColor = ChromaticPalette.emeraldVictory.cgColor
                self.layer.borderWidth = DimensionalMetrics.robustStroke
                self.transform = .identity

            case .invalidated:
                self.selectionIndicator.isHidden = false
                self.selectionIndicator.backgroundColor = ChromaticPalette.crimsonDefeat.withAlphaComponent(0.2)
                self.layer.borderColor = ChromaticPalette.crimsonDefeat.cgColor
                self.layer.borderWidth = DimensionalMetrics.robustStroke
                self.transform = .identity
            }

            self.updateConnectionDotColor()
        }

        if animated {
            UIView.animate(withDuration: TemporalCadence.brisk, animations: stateChange)
        } else {
            stateChange()
        }
    }

    private func updateConnectionDotColor() {
        switch linkageCondition {
        case .dormant:
            connectionDot.backgroundColor = ChromaticPalette.sapphireLink
        case .provisional:
            connectionDot.backgroundColor = ChromaticPalette.sapphireLink
        case .established:
            connectionDot.backgroundColor = ChromaticPalette.sapphireLink
        case .validated:
            connectionDot.backgroundColor = ChromaticPalette.emeraldVictory
        case .invalidated:
            connectionDot.backgroundColor = ChromaticPalette.crimsonDefeat
        }
    }

    // MARK: - Animations

    func executeSuccessAnimation() {
        let bounceAnimation = CAKeyframeAnimation(keyPath: "transform.scale")
        bounceAnimation.values = [1.0, 1.15, 0.95, 1.05, 1.0]
        bounceAnimation.keyTimes = [0, 0.2, 0.4, 0.6, 1.0]
        bounceAnimation.duration = 0.5

        layer.add(bounceAnimation, forKey: "success")

        transitionToCondition(.validated)
    }

    func executeFailureAnimation() {
        let shakeAnimation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        shakeAnimation.values = [0, -10, 10, -10, 10, -5, 5, 0]
        shakeAnimation.keyTimes = [0, 0.125, 0.25, 0.375, 0.5, 0.625, 0.75, 1.0]
        shakeAnimation.duration = 0.4

        layer.add(shakeAnimation, forKey: "shake")

        transitionToCondition(.invalidated)

        // Reset after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            self.transitionToCondition(.dormant)
        }
    }

    func resetToInitialState() {
        transitionToCondition(.dormant, animated: false)
    }
}
