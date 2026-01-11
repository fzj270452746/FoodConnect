//
//  NourishmentWordCard.swift
//  FoodConnect
//
//  Food word label view for the game
//

import UIKit

// MARK: - Nourishment Word Card
class NourishmentWordCard: UIView {

    // MARK: - Properties
    private(set) var nourishment: NourishmentItem?
    private(set) var linkageCondition: LinkageCondition = .dormant
    var cardIndex: Int = 0
    var assignedColor: UIColor = ChromaticPalette.sapphireLink

    // Connection point for drawing lines
    var connectionAnchorPoint: CGPoint {
        let cardCenter = center
        return CGPoint(x: cardCenter.x - bounds.width / 2, y: cardCenter.y)
    }

    // MARK: - UI Components
    private let designationLabel: UILabel = {
        let label = UILabel()
        label.font = TypographySpec.foodWordFont
        label.textColor = ChromaticPalette.obsidianInk
        label.textAlignment = .center
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.7
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let connectionDot: UIView = {
        let view = UIView()
        view.backgroundColor = ChromaticPalette.sapphireLink
        view.layer.cornerRadius = 6
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let backgroundGradient: CAGradientLayer = {
        let gradient = CAGradientLayer()
        gradient.colors = [
            UIColor.white.cgColor,
            ChromaticPalette.parchmentCream.cgColor
        ]
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        return gradient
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
        layer.insertSublayer(backgroundGradient, at: 0)
        addSubview(connectionDot)
        addSubview(designationLabel)

        NSLayoutConstraint.activate([
            connectionDot.centerYAnchor.constraint(equalTo: centerYAnchor),
            connectionDot.leadingAnchor.constraint(equalTo: leadingAnchor, constant: -6),
            connectionDot.widthAnchor.constraint(equalToConstant: 12),
            connectionDot.heightAnchor.constraint(equalToConstant: 12),

            designationLabel.topAnchor.constraint(equalTo: topAnchor, constant: DimensionalMetrics.compactSpacing),
            designationLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: DimensionalMetrics.commodiousSpacing),
            designationLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -DimensionalMetrics.compactSpacing),
            designationLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -DimensionalMetrics.compactSpacing)
        ])
    }

    private func applyVisualStyling() {
        backgroundColor = ChromaticPalette.buttercreamCard
        layer.cornerRadius = DimensionalMetrics.petiteRadius
        layer.borderWidth = DimensionalMetrics.slenderStroke
        layer.borderColor = ChromaticPalette.tangerineZest.withAlphaComponent(0.3).cgColor

        // Shadow
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.shadowRadius = 4
        layer.shadowOpacity = 0.1
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        backgroundGradient.frame = bounds
        backgroundGradient.cornerRadius = layer.cornerRadius
    }

    // MARK: - Configuration

    func configureWithNourishment(_ nourishment: NourishmentItem, atIndex index: Int, color: UIColor) {
        self.nourishment = nourishment
        self.cardIndex = index
        self.assignedColor = color

        designationLabel.text = nourishment.designation
        connectionDot.backgroundColor = color
    }

    // MARK: - State Management

    func transitionToCondition(_ condition: LinkageCondition, animated: Bool = true) {
        linkageCondition = condition

        let stateChange = {
            switch condition {
            case .dormant:
                self.layer.borderColor = ChromaticPalette.tangerineZest.withAlphaComponent(0.3).cgColor
                self.layer.borderWidth = DimensionalMetrics.slenderStroke
                self.backgroundColor = ChromaticPalette.buttercreamCard
                self.transform = .identity

            case .provisional:
                self.layer.borderColor = self.assignedColor.cgColor
                self.layer.borderWidth = DimensionalMetrics.robustStroke
                self.backgroundColor = self.assignedColor.withAlphaComponent(0.1)
                self.transform = CGAffineTransform(scaleX: 1.05, y: 1.05)

            case .established:
                self.layer.borderColor = self.assignedColor.cgColor
                self.layer.borderWidth = DimensionalMetrics.slenderStroke
                self.backgroundColor = self.assignedColor.withAlphaComponent(0.08)
                self.transform = .identity

            case .validated:
                self.layer.borderColor = ChromaticPalette.emeraldVictory.cgColor
                self.layer.borderWidth = DimensionalMetrics.robustStroke
                self.backgroundColor = ChromaticPalette.emeraldVictory.withAlphaComponent(0.15)
                self.connectionDot.backgroundColor = ChromaticPalette.emeraldVictory
                self.transform = .identity

            case .invalidated:
                self.layer.borderColor = ChromaticPalette.crimsonDefeat.cgColor
                self.layer.borderWidth = DimensionalMetrics.robustStroke
                self.backgroundColor = ChromaticPalette.crimsonDefeat.withAlphaComponent(0.15)
                self.connectionDot.backgroundColor = ChromaticPalette.crimsonDefeat
                self.transform = .identity
            }
        }

        if animated {
            UIView.animate(withDuration: TemporalCadence.brisk, animations: stateChange)
        } else {
            stateChange()
        }
    }

    // MARK: - Animations

    func executeSuccessAnimation() {
        let bounceAnimation = CAKeyframeAnimation(keyPath: "transform.scale")
        bounceAnimation.values = [1.0, 1.1, 0.95, 1.02, 1.0]
        bounceAnimation.keyTimes = [0, 0.2, 0.4, 0.6, 1.0]
        bounceAnimation.duration = 0.4

        layer.add(bounceAnimation, forKey: "success")

        transitionToCondition(.validated)
    }

    func executeFailureAnimation() {
        let shakeAnimation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        shakeAnimation.values = [0, -8, 8, -8, 8, -4, 4, 0]
        shakeAnimation.keyTimes = [0, 0.125, 0.25, 0.375, 0.5, 0.625, 0.75, 1.0]
        shakeAnimation.duration = 0.35

        layer.add(shakeAnimation, forKey: "shake")

        transitionToCondition(.invalidated)

        // Reset after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            self.transitionToCondition(.dormant)
        }
    }

    func resetToInitialState() {
        transitionToCondition(.dormant, animated: false)
        connectionDot.backgroundColor = assignedColor
    }
}
