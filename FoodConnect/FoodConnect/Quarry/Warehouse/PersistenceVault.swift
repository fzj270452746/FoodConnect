//
//  PersistenceVault.swift
//  FoodConnect
//
//  Storage manager for high scores and game data
//

import Foundation

// MARK: - Persistence Keys
private struct ArchiveIdentifiers {
    static let archivedChallengeApex = "archived_challenge_apex_score"
    static let archivedTimedApex = "archived_timed_apex_score"
    static let archivedTotalMatches = "archived_total_matches_count"
    static let archivedGamesPlayed = "archived_games_played_count"
    static let archivedHasRatedApp = "archived_has_rated_application"
    static let archivedFirstLaunchDate = "archived_first_launch_date"
    static let archivedLaunchCount = "archived_launch_count"
}

// MARK: - Persistence Vault (Storage Manager)
final class PersistenceVault {

    static let sharedVault = PersistenceVault()

    private let archiveStorage = UserDefaults.standard

    private init() {
        trackApplicationLaunch()
    }

    // MARK: - High Score Management

    var challengeModeApexScore: Int {
        get {
            return archiveStorage.integer(forKey: ArchiveIdentifiers.archivedChallengeApex)
        }
        set {
            if newValue > challengeModeApexScore {
                archiveStorage.set(newValue, forKey: ArchiveIdentifiers.archivedChallengeApex)
                archiveStorage.synchronize()
            }
        }
    }

    var timedModeApexScore: Int {
        get {
            return archiveStorage.integer(forKey: ArchiveIdentifiers.archivedTimedApex)
        }
        set {
            if newValue > timedModeApexScore {
                archiveStorage.set(newValue, forKey: ArchiveIdentifiers.archivedTimedApex)
                archiveStorage.synchronize()
            }
        }
    }

    func preserveApexScore(_ score: Int, forVariant variant: ContestVariant) {
        switch variant {
        case .arduous:
            challengeModeApexScore = score
        case .chronometric:
            timedModeApexScore = score
        }
    }

    func retrieveApexScore(forVariant variant: ContestVariant) -> Int {
        switch variant {
        case .arduous:
            return challengeModeApexScore
        case .chronometric:
            return timedModeApexScore
        }
    }

    // MARK: - Statistics Tracking

    var aggregateMatchesCompleted: Int {
        get {
            return archiveStorage.integer(forKey: ArchiveIdentifiers.archivedTotalMatches)
        }
        set {
            archiveStorage.set(newValue, forKey: ArchiveIdentifiers.archivedTotalMatches)
            archiveStorage.synchronize()
        }
    }

    var aggregateGamesPlayed: Int {
        get {
            return archiveStorage.integer(forKey: ArchiveIdentifiers.archivedGamesPlayed)
        }
        set {
            archiveStorage.set(newValue, forKey: ArchiveIdentifiers.archivedGamesPlayed)
            archiveStorage.synchronize()
        }
    }

    func incrementMatchCount(by quantity: Int = 1) {
        aggregateMatchesCompleted += quantity
    }

    func incrementGamesPlayed() {
        aggregateGamesPlayed += 1
    }

    // MARK: - App Rating

    var hasProvidedRating: Bool {
        get {
            return archiveStorage.bool(forKey: ArchiveIdentifiers.archivedHasRatedApp)
        }
        set {
            archiveStorage.set(newValue, forKey: ArchiveIdentifiers.archivedHasRatedApp)
            archiveStorage.synchronize()
        }
    }

    // MARK: - Launch Tracking

    var applicationLaunchCount: Int {
        get {
            return archiveStorage.integer(forKey: ArchiveIdentifiers.archivedLaunchCount)
        }
        set {
            archiveStorage.set(newValue, forKey: ArchiveIdentifiers.archivedLaunchCount)
            archiveStorage.synchronize()
        }
    }

    var initialLaunchDate: Date? {
        get {
            return archiveStorage.object(forKey: ArchiveIdentifiers.archivedFirstLaunchDate) as? Date
        }
        set {
            archiveStorage.set(newValue, forKey: ArchiveIdentifiers.archivedFirstLaunchDate)
            archiveStorage.synchronize()
        }
    }

    private func trackApplicationLaunch() {
        if initialLaunchDate == nil {
            initialLaunchDate = Date()
        }
        applicationLaunchCount += 1
    }

    // Determine if we should prompt for rating
    func shouldSolicitRating() -> Bool {
        // Show rating prompt after 3 games and hasn't rated yet
        return aggregateGamesPlayed >= 3 && !hasProvidedRating
    }

    // MARK: - Reset Functions

    func obliterateAllData() {
        let domain = Bundle.main.bundleIdentifier!
        archiveStorage.removePersistentDomain(forName: domain)
        archiveStorage.synchronize()
    }

    func resetHighScores() {
        archiveStorage.set(0, forKey: ArchiveIdentifiers.archivedChallengeApex)
        archiveStorage.set(0, forKey: ArchiveIdentifiers.archivedTimedApex)
        archiveStorage.synchronize()
    }
}

// MARK: - Game Statistics Model
struct GameStatisticsSnapshot {
    let challengeApex: Int
    let timedApex: Int
    let totalMatches: Int
    let gamesPlayed: Int

    static func captureCurrentState() -> GameStatisticsSnapshot {
        let vault = PersistenceVault.sharedVault
        return GameStatisticsSnapshot(
            challengeApex: vault.challengeModeApexScore,
            timedApex: vault.timedModeApexScore,
            totalMatches: vault.aggregateMatchesCompleted,
            gamesPlayed: vault.aggregateGamesPlayed
        )
    }
}
