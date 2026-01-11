//
//  InstructionalGuideController.swift
//  FoodConnect
//
//  How to Play tutorial view controller
//

import UIKit

// MARK: - Instructional Guide Controller
class InstructionalGuideController: UIViewController {

    // MARK: - UI Components

    private let scrollableContainer: UIScrollView = {
        let scroll = UIScrollView()
        scroll.showsVerticalScrollIndicator = false
        scroll.translatesAutoresizingMaskIntoConstraints = false
        return scroll
    }()

    private let contentStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = DimensionalMetrics.expansiveSpacing
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    private let headerLabel: UILabel = {
        let label = UILabel()
        label.text = "How to Play"
        label.font = TypographySpec.colossalFont(weight: .bold)
        label.textColor = ChromaticPalette.obsidianInk
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let dismissButton: UIButton = {
        let button = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 22, weight: .medium)
        button.setImage(UIImage(systemName: "xmark.circle.fill", withConfiguration: config), for: .normal)
        button.tintColor = ChromaticPalette.slateWhisper
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = ChromaticPalette.parchmentCream
        assembleViewHierarchy()
        establishLayoutConstraints()
        populateInstructions()
        configureInteractions()
    }

    // MARK: - Setup

    private func assembleViewHierarchy() {
        view.addSubview(dismissButton)
        view.addSubview(headerLabel)
        view.addSubview(scrollableContainer)
        scrollableContainer.addSubview(contentStack)
    }

    private func establishLayoutConstraints() {
        let safeArea = view.safeAreaLayoutGuide

        NSLayoutConstraint.activate([
            dismissButton.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: DimensionalMetrics.commodiousSpacing),
            dismissButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -DimensionalMetrics.commodiousSpacing),
            dismissButton.widthAnchor.constraint(equalToConstant: 32),
            dismissButton.heightAnchor.constraint(equalToConstant: 32),

            headerLabel.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: DimensionalMetrics.commodiousSpacing),
            headerLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            scrollableContainer.topAnchor.constraint(equalTo: headerLabel.bottomAnchor, constant: DimensionalMetrics.expansiveSpacing),
            scrollableContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollableContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollableContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollableContainer.topAnchor),
            contentStack.leadingAnchor.constraint(equalTo: scrollableContainer.leadingAnchor, constant: DimensionalMetrics.expansiveSpacing),
            contentStack.trailingAnchor.constraint(equalTo: scrollableContainer.trailingAnchor, constant: -DimensionalMetrics.expansiveSpacing),
            contentStack.bottomAnchor.constraint(equalTo: scrollableContainer.bottomAnchor, constant: -DimensionalMetrics.expansiveSpacing),
            contentStack.widthAnchor.constraint(equalTo: scrollableContainer.widthAnchor, constant: -DimensionalMetrics.expansiveSpacing * 2)
        ])
    }

    private func configureInteractions() {
        dismissButton.addTarget(self, action: #selector(dismissActivated), for: .touchUpInside)
    }

    private func populateInstructions() {
        // Game Overview
        let overviewCard = createInstructionCard(
            iconName: "gamecontroller.fill",
            iconColor: ChromaticPalette.verdantMeadow,
            title: "Game Overview",
            description: "Food Connection is an educational game where you match animals with their favorite foods. Test your knowledge of animal diets while having fun!"
        )
        contentStack.addArrangedSubview(overviewCard)

        // Challenge Mode
        let challengeCard = createInstructionCard(
            iconName: "trophy.fill",
            iconColor: ChromaticPalette.verdantMeadow,
            title: "Challenge Mode",
            description: """
            • 6 animals appear on the left, 6 foods on the right
            • Each animal has ONE specific favorite food
            • Draw lines to connect animals with their foods
            • Tap "Verify All" when all connections are made
            • All correct = +5 points, continue to next round
            • Any wrong = Game Over
            • Beat your high score!
            """
        )
        contentStack.addArrangedSubview(challengeCard)

        // Timed Mode
        let timedCard = createInstructionCard(
            iconName: "timer",
            iconColor: ChromaticPalette.tangerineZest,
            title: "Timed Mode",
            description: """
            • 60 seconds on the clock
            • Connect animals to ANY food they can eat
            • Correct connection = +10 points
            • Wrong connection = -5 points
            • Complete rounds for more points
            • No game over - play until time runs out!
            """
        )
        contentStack.addArrangedSubview(timedCard)

        // How to Connect
        let connectCard = createInstructionCard(
            iconName: "hand.draw.fill",
            iconColor: ChromaticPalette.ceruleanSky,
            title: "How to Connect",
            description: """
            1. Tap and hold on any animal card
            2. Drag your finger to a food word
            3. Release to create a connection
            4. Tap an animal again to remove its connection
            """
        )
        contentStack.addArrangedSubview(connectCard)

        // Tips
        let tipsCard = createInstructionCard(
            iconName: "lightbulb.fill",
            iconColor: ChromaticPalette.sunflowerGlow,
            title: "Tips & Hints",
            description: """
            • Pandas love Bamboo
            • Bears enjoy Fish and Honey
            • Lions and Tigers prefer Meat
            • Rabbits munch on Carrots
            • Ducks and Roosters eat Worms
            • Penguins feast on Fish
            """
        )
        contentStack.addArrangedSubview(tipsCard)
    }

    private func createInstructionCard(iconName: String, iconColor: UIColor, title: String, description: String) -> UIView {
        let cardView = UIView()
        cardView.backgroundColor = ChromaticPalette.buttercreamCard
        cardView.layer.cornerRadius = DimensionalMetrics.amplifiedRadius
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOffset = CGSize(width: 0, height: 4)
        cardView.layer.shadowRadius = 8
        cardView.layer.shadowOpacity = 0.1
        cardView.translatesAutoresizingMaskIntoConstraints = false

        let iconContainer = UIView()
        iconContainer.backgroundColor = iconColor.withAlphaComponent(0.15)
        iconContainer.layer.cornerRadius = 25
        iconContainer.translatesAutoresizingMaskIntoConstraints = false

        let iconImageView = UIImageView()
        let config = UIImage.SymbolConfiguration(pointSize: 24, weight: .medium)
        iconImageView.image = UIImage(systemName: iconName, withConfiguration: config)
        iconImageView.tintColor = iconColor
        iconImageView.translatesAutoresizingMaskIntoConstraints = false

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = TypographySpec.enlargedFont(weight: .bold)
        titleLabel.textColor = ChromaticPalette.obsidianInk
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let descriptionLabel = UILabel()
        descriptionLabel.text = description
        descriptionLabel.font = TypographySpec.compactFont(weight: .regular)
        descriptionLabel.textColor = ChromaticPalette.slateWhisper
        descriptionLabel.numberOfLines = 0
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false

        cardView.addSubview(iconContainer)
        iconContainer.addSubview(iconImageView)
        cardView.addSubview(titleLabel)
        cardView.addSubview(descriptionLabel)

        NSLayoutConstraint.activate([
            iconContainer.topAnchor.constraint(equalTo: cardView.topAnchor, constant: DimensionalMetrics.commodiousSpacing),
            iconContainer.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: DimensionalMetrics.commodiousSpacing),
            iconContainer.widthAnchor.constraint(equalToConstant: 50),
            iconContainer.heightAnchor.constraint(equalToConstant: 50),

            iconImageView.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),

            titleLabel.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: iconContainer.trailingAnchor, constant: DimensionalMetrics.regularSpacing),
            titleLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -DimensionalMetrics.commodiousSpacing),

            descriptionLabel.topAnchor.constraint(equalTo: iconContainer.bottomAnchor, constant: DimensionalMetrics.regularSpacing),
            descriptionLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: DimensionalMetrics.commodiousSpacing),
            descriptionLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -DimensionalMetrics.commodiousSpacing),
            descriptionLabel.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -DimensionalMetrics.commodiousSpacing)
        ])

        return cardView
    }

    // MARK: - Actions

    @objc private func dismissActivated() {
        dismiss(animated: true)
    }
}
