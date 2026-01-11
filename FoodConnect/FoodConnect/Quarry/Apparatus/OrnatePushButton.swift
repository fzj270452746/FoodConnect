//
//  OrnatePushButton.swift
//  FoodConnect
//
//  Custom styled button with gradient and animations
//

import UIKit

// MARK: - Button Style Variants
enum PushButtonAesthetics {
    case verdantPrimary      // Green primary
    case tangerineSecondary  // Orange secondary
    case ceruleanTertiary    // Blue tertiary
    case coralQuaternary     // Coral/Pink
    case transparentGhost    // Transparent with border
    case customGradient([CGColor])

    var gradientColors: [CGColor] {
        switch self {
        case .verdantPrimary:
            return ChromaticPalette.forestGradient
        case .tangerineSecondary:
            return ChromaticPalette.goldenHourGradient
        case .ceruleanTertiary:
            return ChromaticPalette.oceanGradient
        case .coralQuaternary:
            return ChromaticPalette.sunsetGradient
        case .transparentGhost:
            return [UIColor.clear.cgColor, UIColor.clear.cgColor]
        case .customGradient(let colors):
            return colors
        }
    }

    var textColor: UIColor {
        switch self {
        case .transparentGhost:
            return ChromaticPalette.verdantMeadow
        default:
            return ChromaticPalette.snowWhite
        }
    }
}

// MARK: - Ornate Push Button
class OrnatePushButton: UIButton {

    private var gradientStratum: CAGradientLayer?
    private var aestheticStyle: PushButtonAesthetics = .verdantPrimary
    private var hapticGenerator: UIImpactFeedbackGenerator?

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureInitialAppearance()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureInitialAppearance()
    }

    convenience init(aesthetics: PushButtonAesthetics, inscription: String) {
        self.init(frame: .zero)
        self.aestheticStyle = aesthetics
        setTitle(inscription, for: .normal)
        applyAestheticStyle()
    }

    // MARK: - Configuration

    private func configureInitialAppearance() {
        layer.cornerRadius = DimensionalMetrics.standardRadius
        clipsToBounds = true

        titleLabel?.font = TypographySpec.enlargedFont(weight: .bold)
        contentEdgeInsets = UIEdgeInsets(
            top: DimensionalMetrics.regularSpacing,
            left: DimensionalMetrics.expansiveSpacing,
            bottom: DimensionalMetrics.regularSpacing,
            right: DimensionalMetrics.expansiveSpacing
        )

        setupHapticFeedback()
        addTarget(self, action: #selector(executeCompressionAnimation), for: .touchDown)
        addTarget(self, action: #selector(executeExpansionAnimation), for: [.touchUpInside, .touchUpOutside, .touchCancel])
    }

    private func setupHapticFeedback() {
        hapticGenerator = UIImpactFeedbackGenerator(style: .medium)
        hapticGenerator?.prepare()
    }

    func applyAestheticStyle() {
        setTitleColor(aestheticStyle.textColor, for: .normal)

        if case .transparentGhost = aestheticStyle {
            backgroundColor = .clear
            layer.borderWidth = DimensionalMetrics.slenderStroke
            layer.borderColor = ChromaticPalette.verdantMeadow.cgColor
            gradientStratum?.removeFromSuperlayer()
        } else {
            installGradientStratum()
        }

        applyShadowEffect()
    }

    func configureAesthetics(_ style: PushButtonAesthetics) {
        self.aestheticStyle = style
        applyAestheticStyle()
    }

    private func installGradientStratum() {
        gradientStratum?.removeFromSuperlayer()

        let gradient = CAGradientLayer()
        gradient.colors = aestheticStyle.gradientColors
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        gradient.frame = bounds
        gradient.cornerRadius = DimensionalMetrics.standardRadius

        layer.insertSublayer(gradient, at: 0)
        gradientStratum = gradient
    }

    private func applyShadowEffect() {
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = DimensionalMetrics.shadowOffset
        layer.shadowRadius = DimensionalMetrics.shadowRadius
        layer.shadowOpacity = DimensionalMetrics.moderateShadowOpacity
        layer.masksToBounds = false
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientStratum?.frame = bounds
    }

    // MARK: - Animations

    @objc private func executeCompressionAnimation() {
        hapticGenerator?.impactOccurred()

        UIView.animate(
            withDuration: TemporalCadence.instantaneous,
            delay: 0,
            options: [.allowUserInteraction, .curveEaseIn],
            animations: {
                self.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
                self.alpha = 0.9
            }
        )
    }

    @objc private func executeExpansionAnimation() {
        UIView.animate(
            withDuration: TemporalCadence.brisk,
            delay: 0,
            usingSpringWithDamping: 0.5,
            initialSpringVelocity: 0.5,
            options: [.allowUserInteraction],
            animations: {
                self.transform = .identity
                self.alpha = 1.0
            }
        )
    }

    // MARK: - Public Animation Methods

    func executeShimmerAnimation() {
        let shimmerLayer = CAGradientLayer()
        shimmerLayer.colors = [
            UIColor.white.withAlphaComponent(0).cgColor,
            UIColor.white.withAlphaComponent(0.5).cgColor,
            UIColor.white.withAlphaComponent(0).cgColor
        ]
        shimmerLayer.locations = [0, 0.5, 1]
        shimmerLayer.startPoint = CGPoint(x: 0, y: 0.5)
        shimmerLayer.endPoint = CGPoint(x: 1, y: 0.5)
        shimmerLayer.frame = CGRect(x: -bounds.width, y: 0, width: bounds.width * 2, height: bounds.height)

        layer.addSublayer(shimmerLayer)

        let animation = CABasicAnimation(keyPath: "position.x")
        animation.fromValue = -bounds.width
        animation.toValue = bounds.width * 2
        animation.duration = 1.5
        animation.repeatCount = .infinity

        shimmerLayer.add(animation, forKey: "shimmer")
    }

    func executePulseAnimation() {
        let pulseAnimation = CASpringAnimation(keyPath: "transform.scale")
        pulseAnimation.duration = 0.6
        pulseAnimation.fromValue = 1.0
        pulseAnimation.toValue = 1.05
        pulseAnimation.autoreverses = true
        pulseAnimation.repeatCount = .infinity
        pulseAnimation.initialVelocity = 0.5
        pulseAnimation.damping = 1.0

        layer.add(pulseAnimation, forKey: "pulse")
    }

    func terminateAllAnimations() {
        layer.removeAllAnimations()
    }
}

// MARK: - Circular Icon Button
class CircularIconButton: UIButton {

    private var iconImageView: UIImageView?
    private var backgroundCircle: CAShapeLayer?

    var iconTintColor: UIColor = ChromaticPalette.obsidianInk {
        didSet {
            iconImageView?.tintColor = iconTintColor
        }
    }

    var circleBackgroundColor: UIColor = ChromaticPalette.buttercreamCard {
        didSet {
            backgroundCircle?.fillColor = circleBackgroundColor.cgColor
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureCircularAppearance()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureCircularAppearance()
    }

    convenience init(systemIconName: String, magnitude: CGFloat = 44) {
        self.init(frame: CGRect(x: 0, y: 0, width: magnitude, height: magnitude))
        configureIcon(systemName: systemIconName)
    }

    private func configureCircularAppearance() {
        // Background circle
        let circleLayer = CAShapeLayer()
        circleLayer.fillColor = circleBackgroundColor.cgColor
        layer.insertSublayer(circleLayer, at: 0)
        backgroundCircle = circleLayer

        // Shadow
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.shadowRadius = 4
        layer.shadowOpacity = 0.15

        // Interaction
        addTarget(self, action: #selector(compressionEffect), for: .touchDown)
        addTarget(self, action: #selector(expansionEffect), for: [.touchUpInside, .touchUpOutside, .touchCancel])
    }

    private func configureIcon(systemName: String) {
        let config = UIImage.SymbolConfiguration(pointSize: bounds.width * 0.5, weight: .medium)
        let icon = UIImage(systemName: systemName, withConfiguration: config)

        let imageView = UIImageView(image: icon)
        imageView.tintColor = iconTintColor
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false

        addSubview(imageView)
        NSLayoutConstraint.activate([
            imageView.centerXAnchor.constraint(equalTo: centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: centerYAnchor),
            imageView.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 0.5),
            imageView.heightAnchor.constraint(equalTo: heightAnchor, multiplier: 0.5)
        ])

        iconImageView = imageView
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let circlePath = UIBezierPath(ovalIn: bounds)
        backgroundCircle?.path = circlePath.cgPath
    }

    @objc private func compressionEffect() {
        UIView.animate(withDuration: TemporalCadence.instantaneous) {
            self.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        }
    }

    @objc private func expansionEffect() {
        UIView.animate(withDuration: TemporalCadence.brisk, delay: 0, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.5) {
            self.transform = .identity
        }
    }
}
