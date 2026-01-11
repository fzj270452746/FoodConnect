//
//  ConfigurationPanelController.swift
//  FoodConnect
//
//  Settings panel view controller
//

import UIKit
import StoreKit

// MARK: - Configuration Panel Controller
class ConfigurationPanelController: UIViewController {

    // MARK: - UI Components

    private let headerLabel: UILabel = {
        let label = UILabel()
        label.text = "Settings"
        label.font = TypographySpec.grandeurFont(weight: .bold)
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

    private let optionsStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = DimensionalMetrics.regularSpacing
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    private let statisticsCard: UIView = {
        let view = UIView()
        view.backgroundColor = ChromaticPalette.buttercreamCard
        view.layer.cornerRadius = DimensionalMetrics.standardRadius
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let gamesPlayedLabel: UILabel = {
        let label = UILabel()
        label.font = TypographySpec.compactFont(weight: .medium)
        label.textColor = ChromaticPalette.slateWhisper
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let matchesCompletedLabel: UILabel = {
        let label = UILabel()
        label.font = TypographySpec.compactFont(weight: .medium)
        label.textColor = ChromaticPalette.slateWhisper
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let versionLabel: UILabel = {
        let label = UILabel()
        label.font = TypographySpec.diminutiveFont(weight: .regular)
        label.textColor = ChromaticPalette.slateWhisper
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = ChromaticPalette.parchmentCream
        assembleViewHierarchy()
        establishLayoutConstraints()
        configureInteractions()
        populateStatistics()
    }

    // MARK: - Setup

    private func assembleViewHierarchy() {
        view.addSubview(dismissButton)
        view.addSubview(headerLabel)
        view.addSubview(optionsStack)
        view.addSubview(statisticsCard)
        view.addSubview(versionLabel)

        statisticsCard.addSubview(gamesPlayedLabel)
        statisticsCard.addSubview(matchesCompletedLabel)

        // Add option buttons
        let rateButton = createOptionRow(iconName: "star.fill", iconColor: ChromaticPalette.sunflowerGlow, title: "Rate App")
        rateButton.addTarget(self, action: #selector(rateAppActivated), for: .touchUpInside)
        optionsStack.addArrangedSubview(rateButton)

        let shareButton = createOptionRow(iconName: "square.and.arrow.up", iconColor: ChromaticPalette.ceruleanSky, title: "Share App")
        shareButton.addTarget(self, action: #selector(shareAppActivated), for: .touchUpInside)
        optionsStack.addArrangedSubview(shareButton)

        let resetButton = createOptionRow(iconName: "arrow.counterclockwise", iconColor: ChromaticPalette.crimsonDefeat, title: "Reset High Scores")
        resetButton.addTarget(self, action: #selector(resetScoresActivated), for: .touchUpInside)
        optionsStack.addArrangedSubview(resetButton)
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

            optionsStack.topAnchor.constraint(equalTo: headerLabel.bottomAnchor, constant: DimensionalMetrics.generousSpacing),
            optionsStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: DimensionalMetrics.expansiveSpacing),
            optionsStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -DimensionalMetrics.expansiveSpacing),

            statisticsCard.topAnchor.constraint(equalTo: optionsStack.bottomAnchor, constant: DimensionalMetrics.generousSpacing),
            statisticsCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: DimensionalMetrics.expansiveSpacing),
            statisticsCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -DimensionalMetrics.expansiveSpacing),

            gamesPlayedLabel.topAnchor.constraint(equalTo: statisticsCard.topAnchor, constant: DimensionalMetrics.commodiousSpacing),
            gamesPlayedLabel.leadingAnchor.constraint(equalTo: statisticsCard.leadingAnchor, constant: DimensionalMetrics.commodiousSpacing),
            gamesPlayedLabel.trailingAnchor.constraint(equalTo: statisticsCard.trailingAnchor, constant: -DimensionalMetrics.commodiousSpacing),

            matchesCompletedLabel.topAnchor.constraint(equalTo: gamesPlayedLabel.bottomAnchor, constant: DimensionalMetrics.compactSpacing),
            matchesCompletedLabel.leadingAnchor.constraint(equalTo: statisticsCard.leadingAnchor, constant: DimensionalMetrics.commodiousSpacing),
            matchesCompletedLabel.trailingAnchor.constraint(equalTo: statisticsCard.trailingAnchor, constant: -DimensionalMetrics.commodiousSpacing),
            matchesCompletedLabel.bottomAnchor.constraint(equalTo: statisticsCard.bottomAnchor, constant: -DimensionalMetrics.commodiousSpacing),

            versionLabel.bottomAnchor.constraint(equalTo: safeArea.bottomAnchor, constant: -DimensionalMetrics.commodiousSpacing),
            versionLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    private func configureInteractions() {
        dismissButton.addTarget(self, action: #selector(dismissActivated), for: .touchUpInside)
    }

    private func createOptionRow(iconName: String, iconColor: UIColor, title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.backgroundColor = ChromaticPalette.buttercreamCard
        button.layer.cornerRadius = DimensionalMetrics.standardRadius
        button.contentHorizontalAlignment = .left
        button.translatesAutoresizingMaskIntoConstraints = false

        let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .medium)
        let icon = UIImage(systemName: iconName, withConfiguration: config)

        button.setImage(icon, for: .normal)
        button.setTitle("  \(title)", for: .normal)
        button.setTitleColor(ChromaticPalette.obsidianInk, for: .normal)
        button.tintColor = iconColor
        button.titleLabel?.font = TypographySpec.standardFont(weight: .medium)
        button.contentEdgeInsets = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)

        button.heightAnchor.constraint(equalToConstant: 54).isActive = true

        return button
    }

    private func populateStatistics() {
        let vault = PersistenceVault.sharedVault
        gamesPlayedLabel.text = "Games Played: \(vault.aggregateGamesPlayed)"
        matchesCompletedLabel.text = "Matches Completed: \(vault.aggregateMatchesCompleted)"

        if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
            versionLabel.text = "Version \(version)"
        } else {
            versionLabel.text = "Version 1.0"
        }
    }

    // MARK: - Actions

    @objc private func dismissActivated() {
        dismiss(animated: true)
    }

    @objc private func rateAppActivated() {
        if #available(iOS 14.0, *) {
            if let windowScene = view.window?.windowScene {
                SKStoreReviewController.requestReview(in: windowScene)
            }
        }
        PersistenceVault.sharedVault.hasProvidedRating = true
    }

    @objc private func shareAppActivated() {
        let shareText = "Check out Food Connection - a fun game to learn about animal diets!"
        // Replace with actual App Store URL when published
        let shareURL = URL(string: "https://apps.apple.com")!

        let activityController = UIActivityViewController(
            activityItems: [shareText, shareURL],
            applicationActivities: nil
        )

        if let popover = activityController.popoverPresentationController {
            popover.sourceView = view
            popover.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 0, height: 0)
        }

        present(activityController, animated: true)
    }

    @objc private func resetScoresActivated() {
        let dialogue = ElegantDialogueView()
        dialogue.configureDialogue(
            headline: "Reset Scores?",
            narrative: "This will delete all your high scores. This action cannot be undone.",
            emblemSystemName: "exclamationmark.triangle.fill",
            actions: [
                DialogueActionItem(inscription: "Cancel", aesthetics: .transparentGhost, handler: nil),
                DialogueActionItem(inscription: "Reset", aesthetics: .coralQuaternary) { [weak self] in
                    PersistenceVault.sharedVault.resetHighScores()
                    self?.showResetConfirmation()
                }
            ]
        )
        dialogue.manifestWithAnimation(in: view)
    }

    private func showResetConfirmation() {
        let confirmDialogue = ElegantDialogueView()
        confirmDialogue.configureDialogue(
            headline: "Done!",
            narrative: "High scores have been reset.",
            emblemSystemName: "checkmark.circle.fill",
            actions: [
                DialogueActionItem(inscription: "OK", aesthetics: .verdantPrimary, handler: nil)
            ]
        )
        confirmDialogue.manifestWithAnimation(in: view)
    }
}
