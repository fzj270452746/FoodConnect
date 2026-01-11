//
//  CreatureNourishmentData.swift
//  FoodConnect
//
//  Animal and Food data models with their relationships
//

import UIKit

// MARK: - Nourishment (Food) Model
struct NourishmentItem: Hashable {
    let designation: String        // Food name in English
    let identifier: String         // Unique ID

    init(designation: String) {
        self.designation = designation
        self.identifier = designation.lowercased().replacingOccurrences(of: " ", with: "_")
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(identifier)
    }

    static func == (lhs: NourishmentItem, rhs: NourishmentItem) -> Bool {
        return lhs.identifier == rhs.identifier
    }
}

// MARK: - Creature (Animal) Model
struct WildCreature: Hashable {
    let appellation: String        // Animal name
    let portraitAsset: String      // Image asset name
    let preferredNourishment: [NourishmentItem]  // Foods this animal eats
    let primarySustenance: NourishmentItem       // Main/favorite food

    init(appellation: String, portraitAsset: String, nourishmentList: [String], primaryFood: String) {
        self.appellation = appellation
        self.portraitAsset = portraitAsset
        self.preferredNourishment = nourishmentList.map { NourishmentItem(designation: $0) }
        self.primarySustenance = NourishmentItem(designation: primaryFood)
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(appellation)
    }

    static func == (lhs: WildCreature, rhs: WildCreature) -> Bool {
        return lhs.appellation == rhs.appellation
    }

    func canConsume(nourishment: NourishmentItem) -> Bool {
        return preferredNourishment.contains(nourishment)
    }
}

// MARK: - Bestiary (Animal Collection)
final class BestiaryRepository {

    static let sharedInstance = BestiaryRepository()

    private(set) var creatureCollection: [WildCreature] = []
    private(set) var nourishmentCatalog: [NourishmentItem] = []

    private init() {
        initializeCreatures()
        compileNourishmentCatalog()
    }

    private func initializeCreatures() {
        creatureCollection = [
            // Herbivores
            WildCreature(
                appellation: "Panda",
                portraitAsset: "panda",
                nourishmentList: ["Bamboo", "Fruits", "Vegetables"],
                primaryFood: "Bamboo"
            ),
            WildCreature(
                appellation: "Elephant",
                portraitAsset: "elephant",
                nourishmentList: ["Grass", "Leaves", "Fruits", "Vegetables", "Hay"],
                primaryFood: "Grass"
            ),
            WildCreature(
                appellation: "Rabbit",
                portraitAsset: "rabbit",
                nourishmentList: ["Carrots", "Hay", "Vegetables", "Grass"],
                primaryFood: "Carrots"
            ),
            WildCreature(
                appellation: "Koala",
                portraitAsset: "koala",
                nourishmentList: ["Eucalyptus", "Leaves"],
                primaryFood: "Eucalyptus"
            ),
            WildCreature(
                appellation: "Cow",
                portraitAsset: "cow",
                nourishmentList: ["Grass", "Hay", "Grains"],
                primaryFood: "Grass"
            ),
            WildCreature(
                appellation: "Horse",
                portraitAsset: "horse",
                nourishmentList: ["Hay", "Grass", "Oats", "Carrots", "Apples"],
                primaryFood: "Hay"
            ),
            WildCreature(
                appellation: "Donkey",
                portraitAsset: "donkey",
                nourishmentList: ["Hay", "Grass", "Grains", "Carrots"],
                primaryFood: "Hay"
            ),
            WildCreature(
                appellation: "Sheep",
                portraitAsset: "sheep",
                nourishmentList: ["Grass", "Hay", "Grains"],
                primaryFood: "Grass"
            ),
            WildCreature(
                appellation: "Deer",
                portraitAsset: "deer",
                nourishmentList: ["Leaves", "Grass", "Fruits", "Acorns"],
                primaryFood: "Leaves"
            ),
            WildCreature(
                appellation: "Sika Deer",
                portraitAsset: "sika deer",
                nourishmentList: ["Leaves", "Grass", "Fruits", "Bark"],
                primaryFood: "Leaves"
            ),
            WildCreature(
                appellation: "Zebra",
                portraitAsset: "zebra",
                nourishmentList: ["Grass", "Leaves", "Hay"],
                primaryFood: "Grass"
            ),
            WildCreature(
                appellation: "Hippo",
                portraitAsset: "hippo",
                nourishmentList: ["Grass", "Fruits", "Vegetables"],
                primaryFood: "Grass"
            ),
            WildCreature(
                appellation: "Squirrel",
                portraitAsset: "squirrel",
                nourishmentList: ["Nuts", "Acorns", "Seeds", "Fruits"],
                primaryFood: "Nuts"
            ),
            WildCreature(
                appellation: "Sloth",
                portraitAsset: "sloth",
                nourishmentList: ["Leaves", "Fruits", "Buds"],
                primaryFood: "Leaves"
            ),

            // Omnivores
            WildCreature(
                appellation: "Bear",
                portraitAsset: "bear",
                nourishmentList: ["Fish", "Honey", "Berries", "Fruits", "Meat"],
                primaryFood: "Fish"
            ),
            WildCreature(
                appellation: "Pig",
                portraitAsset: "pig",
                nourishmentList: ["Vegetables", "Fruits", "Grains", "Scraps"],
                primaryFood: "Vegetables"
            ),
            WildCreature(
                appellation: "Monkey",
                portraitAsset: "monkey",
                nourishmentList: ["Bananas", "Fruits", "Nuts", "Insects"],
                primaryFood: "Bananas"
            ),
            WildCreature(
                appellation: "Raccoon",
                portraitAsset: "raccoon",
                nourishmentList: ["Fruits", "Nuts", "Insects", "Fish", "Eggs"],
                primaryFood: "Fruits"
            ),
            WildCreature(
                appellation: "Hedgehog",
                portraitAsset: "hedgehog",
                nourishmentList: ["Insects", "Worms", "Fruits", "Eggs"],
                primaryFood: "Insects"
            ),
            WildCreature(
                appellation: "Dog",
                portraitAsset: "dog",
                nourishmentList: ["Meat", "Bones", "Dog Food", "Vegetables"],
                primaryFood: "Meat"
            ),
            WildCreature(
                appellation: "Fox",
                portraitAsset: "fox",
                nourishmentList: ["Meat", "Berries", "Insects", "Eggs", "Mice"],
                primaryFood: "Meat"
            ),

            // Carnivores
            WildCreature(
                appellation: "Lion",
                portraitAsset: "lion",
                nourishmentList: ["Meat", "Prey"],
                primaryFood: "Meat"
            ),
            WildCreature(
                appellation: "Tiger",
                portraitAsset: "tiger",
                nourishmentList: ["Meat", "Prey", "Fish"],
                primaryFood: "Meat"
            ),
            WildCreature(
                appellation: "Crocodile",
                portraitAsset: "crocodile",
                nourishmentList: ["Fish", "Meat", "Prey"],
                primaryFood: "Fish"
            ),
            WildCreature(
                appellation: "Snake",
                portraitAsset: "snake",
                nourishmentList: ["Mice", "Eggs", "Insects", "Prey"],
                primaryFood: "Mice"
            ),
            WildCreature(
                appellation: "Owl",
                portraitAsset: "owl",
                nourishmentList: ["Mice", "Insects", "Fish", "Prey"],
                primaryFood: "Mice"
            ),

            // Birds
            WildCreature(
                appellation: "Duck",
                portraitAsset: "duck",
                nourishmentList: ["Worms", "Insects", "Seeds", "Grains", "Fish"],
                primaryFood: "Worms"
            ),
            WildCreature(
                appellation: "Rooster",
                portraitAsset: "rooster",
                nourishmentList: ["Worms", "Insects", "Seeds", "Grains"],
                primaryFood: "Worms"
            ),
            WildCreature(
                appellation: "Penguin",
                portraitAsset: "penguin",
                nourishmentList: ["Fish", "Squid", "Krill"],
                primaryFood: "Fish"
            )
        ]
    }

    private func compileNourishmentCatalog() {
        var uniqueFoods = Set<NourishmentItem>()
        for creature in creatureCollection {
            for food in creature.preferredNourishment {
                uniqueFoods.insert(food)
            }
        }
        nourishmentCatalog = Array(uniqueFoods).sorted { $0.designation < $1.designation }
    }

    // Get random creatures without duplicates
    func selectRandomCreatures(quantity: Int) -> [WildCreature] {
        guard quantity <= creatureCollection.count else {
            return creatureCollection.shuffled()
        }
        return Array(creatureCollection.shuffled().prefix(quantity))
    }

    // For Challenge Mode: Get unique foods for selected animals (one food per animal)
    func generateChallengeFoods(for creatures: [WildCreature]) -> [NourishmentItem] {
        var assignedFoods: [NourishmentItem] = []
        var usedFoods = Set<NourishmentItem>()

        for creature in creatures {
            // Try to find a unique food for this creature
            let availableFoods = creature.preferredNourishment.filter { !usedFoods.contains($0) }

            if let selectedFood = availableFoods.randomElement() {
                assignedFoods.append(selectedFood)
                usedFoods.insert(selectedFood)
            } else {
                // If no unique food available, use primary sustenance
                assignedFoods.append(creature.primarySustenance)
            }
        }

        return assignedFoods.shuffled()
    }

    // For Timed Mode: Get all possible foods for selected animals
    func generateTimedModeFoods(for creatures: [WildCreature]) -> [NourishmentItem] {
        var allFoods = Set<NourishmentItem>()
        for creature in creatures {
            for food in creature.preferredNourishment {
                allFoods.insert(food)
            }
        }
        return Array(allFoods).shuffled()
    }

    // Validate connection for Challenge Mode
    func validateChallengeConnection(creature: WildCreature, nourishment: NourishmentItem, expectedFood: NourishmentItem) -> Bool {
        return nourishment == expectedFood && creature.canConsume(nourishment: nourishment)
    }

    // Validate connection for Timed Mode
    func validateTimedConnection(creature: WildCreature, nourishment: NourishmentItem) -> Bool {
        return creature.canConsume(nourishment: nourishment)
    }
}

// MARK: - Game Session Data
enum ContestVariant {
    case arduous      // Challenge Mode
    case chronometric // Timed Mode
}

struct MatchingPair {
    let creature: WildCreature
    let nourishment: NourishmentItem
    var isValidated: Bool = false
}

class GameSessionData {
    var contestVariant: ContestVariant
    var selectedCreatures: [WildCreature] = []
    var availableNourishments: [NourishmentItem] = []
    var establishedConnections: [MatchingPair] = []
    var accumulatedScore: Int = 0
    var remainingSeconds: Int = 60

    // For Challenge Mode: track expected connections
    var expectedConnections: [WildCreature: NourishmentItem] = [:]

    init(variant: ContestVariant) {
        self.contestVariant = variant
    }

    func initializeSession() {
        let bestiary = BestiaryRepository.sharedInstance
        selectedCreatures = bestiary.selectRandomCreatures(quantity: 5)
        establishedConnections = []

        switch contestVariant {
        case .arduous:
            let foods = bestiary.generateChallengeFoods(for: selectedCreatures)
            availableNourishments = foods
            // Create expected connections mapping
            for (index, creature) in selectedCreatures.enumerated() {
                expectedConnections[creature] = foods[index]
            }
        case .chronometric:
            availableNourishments = bestiary.generateTimedModeFoods(for: selectedCreatures)
            remainingSeconds = 60
        }
    }

    func resetSession() {
        accumulatedScore = 0
        establishedConnections = []
        expectedConnections = [:]
        initializeSession()
    }
}
