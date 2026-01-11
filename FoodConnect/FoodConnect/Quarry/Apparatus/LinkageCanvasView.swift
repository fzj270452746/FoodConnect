//
//  LinkageCanvasView.swift
//  FoodConnect
//
//  Connection line drawing view for the game
//

import UIKit

// MARK: - Connection Data Model
struct LinkageConnection {
    let creatureCard: CreaturePortraitCard
    let nourishmentCard: NourishmentWordCard
    let lineColor: UIColor
    var isValidated: Bool = false
}

// MARK: - Linkage Canvas Delegate
protocol LinkageCanvasDelegate: AnyObject {
    func canvasDidEstablishConnection(_ canvas: LinkageCanvasView, creature: CreaturePortraitCard, nourishment: NourishmentWordCard)
    func canvasWillBeginDragging(_ canvas: LinkageCanvasView, from creature: CreaturePortraitCard)
    func canvasDidCancelDragging(_ canvas: LinkageCanvasView)
}

// MARK: - Linkage Canvas View
class LinkageCanvasView: UIView {

    // MARK: - Properties
    weak var delegate: LinkageCanvasDelegate?

    private var establishedConnections: [LinkageConnection] = []
    private var activeConnection: (start: CGPoint, end: CGPoint, color: UIColor)?
    private var draggingFromCreature: CreaturePortraitCard?

    private var creatureCards: [CreaturePortraitCard] = []
    private var nourishmentCards: [NourishmentWordCard] = []

    private var colorIndex: Int = 0

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isUserInteractionEnabled = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Configuration

    func configureWithCards(creatures: [CreaturePortraitCard], nourishments: [NourishmentWordCard]) {
        self.creatureCards = creatures
        self.nourishmentCards = nourishments
        colorIndex = 0
    }

    func clearAllConnections() {
        establishedConnections.removeAll()
        activeConnection = nil
        draggingFromCreature = nil
        colorIndex = 0

        for card in creatureCards {
            card.resetToInitialState()
        }
        for card in nourishmentCards {
            card.resetToInitialState()
        }

        setNeedsDisplay()
    }

    func removeConnectionsForCreature(_ creature: CreaturePortraitCard) {
        establishedConnections.removeAll { $0.creatureCard === creature }
        setNeedsDisplay()
    }

    private func nextLineColor() -> UIColor {
        let color = ChromaticPalette.linkageHues[colorIndex % ChromaticPalette.linkageHues.count]
        colorIndex += 1
        return color
    }

    // MARK: - Drawing

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }

        // Draw established connections
        for connection in establishedConnections {
            let startPoint = connectionPoint(for: connection.creatureCard)
            let endPoint = connectionPoint(for: connection.nourishmentCard)
            drawConnectionLine(
                context: context,
                from: startPoint,
                to: endPoint,
                color: connection.lineColor,
                isValidated: connection.isValidated
            )
        }

        // Draw active dragging connection
        if let active = activeConnection {
            drawConnectionLine(
                context: context,
                from: active.start,
                to: active.end,
                color: active.color,
                isActive: true
            )
        }
    }

    private func drawConnectionLine(context: CGContext, from start: CGPoint, to end: CGPoint, color: UIColor, isValidated: Bool = false, isActive: Bool = false) {
        context.saveGState()

        let path = createCurvedPath(from: start, to: end)

        // Shadow for depth
        if !isActive {
            context.setShadow(offset: CGSize(width: 0, height: 2), blur: 4, color: UIColor.black.withAlphaComponent(0.2).cgColor)
        }

        // Line style
        context.setLineWidth(isActive ? DimensionalMetrics.robustStroke : DimensionalMetrics.connectionStroke)
        context.setLineCap(.round)
        context.setLineJoin(.round)

        if isActive {
            // Dashed line for active connection
            context.setLineDash(phase: 0, lengths: [8, 4])
            context.setStrokeColor(color.withAlphaComponent(0.8).cgColor)
        } else {
            context.setStrokeColor(color.cgColor)
        }

        context.addPath(path)
        context.strokePath()

        // Draw endpoint circles
        if !isActive {
            drawEndpointCircle(context: context, at: start, color: color)
            drawEndpointCircle(context: context, at: end, color: color)
        }

        context.restoreGState()
    }

    private func createCurvedPath(from start: CGPoint, to end: CGPoint) -> CGPath {
        let path = CGMutablePath()
        path.move(to: start)

        // Create a smooth bezier curve
        let controlOffset = (end.x - start.x) * 0.4
        let controlPoint1 = CGPoint(x: start.x + controlOffset, y: start.y)
        let controlPoint2 = CGPoint(x: end.x - controlOffset, y: end.y)

        path.addCurve(to: end, control1: controlPoint1, control2: controlPoint2)

        return path
    }

    private func drawEndpointCircle(context: CGContext, at point: CGPoint, color: UIColor) {
        let radius: CGFloat = 5
        let rect = CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2)

        context.setFillColor(color.cgColor)
        context.fillEllipse(in: rect)

        context.setStrokeColor(UIColor.white.cgColor)
        context.setLineWidth(1.5)
        context.strokeEllipse(in: rect)
    }

    // MARK: - Helper Methods

    private func frameInCanvas(for card: UIView) -> CGRect {
        guard let superview = card.superview else { return .zero }
        return superview.convert(card.frame, to: self)
    }

    private func connectionPoint(for creatureCard: CreaturePortraitCard) -> CGPoint {
        let frameInSelf = frameInCanvas(for: creatureCard)
        return CGPoint(x: frameInSelf.maxX, y: frameInSelf.midY)
    }

    private func connectionPoint(for nourishmentCard: NourishmentWordCard) -> CGPoint {
        let frameInSelf = frameInCanvas(for: nourishmentCard)
        return CGPoint(x: frameInSelf.minX, y: frameInSelf.midY)
    }

    // MARK: - Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)

        // Check if touch started on a creature card
        for card in creatureCards {
            let cardFrame = frameInCanvas(for: card)
            if cardFrame.contains(location) {
                // Check if this creature already has a connection
                if let existingConnection = establishedConnections.first(where: { $0.creatureCard === card }) {
                    // Remove existing connection
                    establishedConnections.removeAll { $0.creatureCard === card }
                    existingConnection.nourishmentCard.resetToInitialState()
                    card.resetToInitialState()
                }

                draggingFromCreature = card
                card.transitionToCondition(.provisional)

                let lineColor = nextLineColor()
                activeConnection = (
                    start: connectionPoint(for: card),
                    end: location,
                    color: lineColor
                )

                delegate?.canvasWillBeginDragging(self, from: card)
                setNeedsDisplay()
                return
            }
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first,
              let creature = draggingFromCreature,
              var active = activeConnection else { return }

        let location = touch.location(in: self)
        active.start = connectionPoint(for: creature)
        active.end = location
        activeConnection = active

        // Highlight nourishment card if hovering
        for card in nourishmentCards {
            let cardFrame = frameInCanvas(for: card)
            if cardFrame.contains(location) {
                card.transitionToCondition(.provisional)
            } else if card.linkageCondition == .provisional {
                card.transitionToCondition(.dormant)
            }
        }

        setNeedsDisplay()
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first,
              let creature = draggingFromCreature,
              let active = activeConnection else {
            cancelDragging()
            return
        }

        let location = touch.location(in: self)

        // Check if released on a nourishment card
        for card in nourishmentCards {
            let cardFrame = frameInCanvas(for: card)
            if cardFrame.contains(location) {
                // Establish connection
                let connection = LinkageConnection(
                    creatureCard: creature,
                    nourishmentCard: card,
                    lineColor: active.color
                )
                establishedConnections.append(connection)

                creature.transitionToCondition(.established)
                card.transitionToCondition(.established)

                delegate?.canvasDidEstablishConnection(self, creature: creature, nourishment: card)

                finishDragging()
                return
            }
        }

        // Released in empty space - cancel
        cancelDragging()
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        cancelDragging()
    }

    private func finishDragging() {
        activeConnection = nil
        draggingFromCreature = nil
        setNeedsDisplay()
    }

    private func cancelDragging() {
        if let creature = draggingFromCreature {
            creature.transitionToCondition(.dormant)
        }

        for card in nourishmentCards {
            if card.linkageCondition == .provisional {
                card.transitionToCondition(.dormant)
            }
        }

        activeConnection = nil
        draggingFromCreature = nil
        delegate?.canvasDidCancelDragging(self)
        setNeedsDisplay()
    }

    // MARK: - Validation Animations

    func animateSuccessForConnection(creature: CreaturePortraitCard, nourishment: NourishmentWordCard) {
        if let index = establishedConnections.firstIndex(where: { $0.creatureCard === creature && $0.nourishmentCard === nourishment }) {
            establishedConnections[index].isValidated = true
        }

        creature.executeSuccessAnimation()
        nourishment.executeSuccessAnimation()

        // Change line color to green
        setNeedsDisplay()
    }

    func animateFailureForConnection(creature: CreaturePortraitCard, nourishment: NourishmentWordCard) {
        creature.executeFailureAnimation()
        nourishment.executeFailureAnimation()

        // Remove the connection
        establishedConnections.removeAll { $0.creatureCard === creature && $0.nourishmentCard === nourishment }

        setNeedsDisplay()
    }

    func markAllConnectionsAsValidated() {
        for i in 0..<establishedConnections.count {
            establishedConnections[i].isValidated = true
        }

        for card in creatureCards {
            card.transitionToCondition(.validated)
        }
        for card in nourishmentCards {
            card.transitionToCondition(.validated)
        }

        setNeedsDisplay()
    }

    // MARK: - Query Methods

    func getConnectionCount() -> Int {
        return establishedConnections.count
    }

    func getAllConnections() -> [LinkageConnection] {
        return establishedConnections
    }

    func hasConnectionForCreature(_ creature: CreaturePortraitCard) -> Bool {
        return establishedConnections.contains { $0.creatureCard === creature }
    }
}
