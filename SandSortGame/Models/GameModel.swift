import Foundation
import Combine

struct MoveRecord {
    let from: Int
    let to: Int
    let color: SandColor
    let amount: Int
}

@MainActor
final class GameModel: ObservableObject {
    @Published var bottles: [Bottle] = []
    @Published var selectedIndex: Int? = nil
    @Published var moves: Int = 0
    @Published var isComplete: Bool = false
    @Published var statusMessage: String = "Toque em uma garrafa para selecionar"

    private var history: [MoveRecord] = []

    let bottleCount: Int
    let colorCount: Int

    init(bottleCount: Int = 8, colorCount: Int = 6) {
        self.bottleCount = bottleCount
        self.colorCount = min(colorCount, SandColor.allCases.count)
        newGame()
    }

    func newGame() {
        selectedIndex = nil
        moves = 0
        isComplete = false
        history = []
        statusMessage = "Toque em uma garrafa para selecionar"
        bottles = Self.generateLevel(bottleCount: bottleCount, colorCount: colorCount)
    }

    func selectBottle(at index: Int) {
        guard bottles.indices.contains(index) else { return }
        guard !isComplete else { return }

        if let selected = selectedIndex {
            if selected == index {
                selectedIndex = nil
                statusMessage = "Seleção cancelada"
                return
            }
            // Attempt pour from selected -> index
            if canPour(from: selected, to: index) {
                pour(from: selected, to: index)
                selectedIndex = nil
            } else {
                // If tapped bottle can be a new source, switch selection
                if !bottles[index].isEmpty {
                    selectedIndex = index
                    statusMessage = "Selecione a garrafa de destino"
                } else {
                    statusMessage = "Movimento inválido"
                    selectedIndex = nil
                }
            }
        } else {
            if bottles[index].isEmpty {
                statusMessage = "Essa garrafa está vazia"
            } else {
                selectedIndex = index
                statusMessage = "Selecione a garrafa de destino"
            }
        }
    }

    func canPour(from sourceIndex: Int, to destIndex: Int) -> Bool {
        guard sourceIndex != destIndex,
              bottles.indices.contains(sourceIndex),
              bottles.indices.contains(destIndex) else { return false }
        let source = bottles[sourceIndex]
        let dest = bottles[destIndex]
        guard let top = source.topLayer, top.amount > 0 else { return false }
        guard dest.freeSpace > 0 else { return false }
        if let destTop = dest.topLayer {
            return destTop.color == top.color
        }
        return true // empty destination accepts any color
    }

    func pour(from sourceIndex: Int, to destIndex: Int) {
        guard canPour(from: sourceIndex, to: destIndex) else { return }
        var source = bottles[sourceIndex]
        var dest = bottles[destIndex]
        guard var top = source.topLayer else { return }

        // Pour the contiguous top color amount (may be multiple merged conceptually, but we store merged)
        let pourAmount = min(top.amount, dest.freeSpace)
        guard pourAmount > 0 else { return }

        // Remove from source
        top.amount -= pourAmount
        if top.amount == 0 {
            source.layers.removeLast()
        } else {
            source.layers[source.layers.count - 1] = top
        }

        // Add to destination
        if let destTop = dest.topLayer, destTop.color == top.color {
            dest.layers[dest.layers.count - 1].amount += pourAmount
        } else {
            dest.layers.append(SandLayer(color: top.color, amount: pourAmount))
        }

        source.normalize()
        dest.normalize()
        bottles[sourceIndex] = source
        bottles[destIndex] = dest

        history.append(MoveRecord(from: sourceIndex, to: destIndex, color: top.color, amount: pourAmount))
        moves += 1

        checkCompletion()
        if !isComplete {
            statusMessage = "Boa! Continue organizando as cores."
        }
    }

    func undo() {
        guard let last = history.popLast() else {
            statusMessage = "Nada para desfazer"
            return
        }
        // Reverse the move
        var source = bottles[last.to]
        var dest = bottles[last.from]
        guard var top = source.topLayer, top.color == last.color else {
            // Fallback: rebuild not possible; ignore
            history.append(last)
            statusMessage = "Não foi possível desfazer"
            return
        }
        let amount = min(last.amount, top.amount)
        top.amount -= amount
        if top.amount == 0 {
            source.layers.removeLast()
        } else {
            source.layers[source.layers.count - 1] = top
        }
        if let destTop = dest.topLayer, destTop.color == last.color {
            dest.layers[dest.layers.count - 1].amount += amount
        } else {
            dest.layers.append(SandLayer(color: last.color, amount: amount))
        }
        source.normalize()
        dest.normalize()
        bottles[last.to] = source
        bottles[last.from] = dest
        moves = max(0, moves - 1)
        isComplete = false
        selectedIndex = nil
        statusMessage = "Movimento desfeito"
    }

    private func checkCompletion() {
        // Complete when every non-empty bottle is solved (full & single color) and no mixed bottles remain.
        let nonEmpty = bottles.filter { !$0.isEmpty }
        guard !nonEmpty.isEmpty else { return }
        let allSolved = nonEmpty.allSatisfy { $0.isSolved }
        if allSolved {
            isComplete = true
            statusMessage = "Parabéns! Você organizou todas as cores!"
        }
    }

    // MARK: - Level Generation

    static func generateLevel(bottleCount: Int, colorCount: Int) -> [Bottle] {
        // We create `colorCount` filled bottles worth of sand (each 100 units) and (bottleCount - colorCount) empty bottles.
        // Each color has exactly 100 units total, distributed randomly across the filled bottles.
        let filledCount = min(colorCount, bottleCount)
        let emptyCount = max(0, bottleCount - filledCount)
        let colors = Array(SandColor.allCases.prefix(colorCount))

        // Build 100 units per color as "particles" of 5% chunks (20 chunks per color) for nicer layering.
        let chunkSize = 5
        let chunksPerColor = 100 / chunkSize

        var chunks: [(color: SandColor, amount: Int)] = []
        for color in colors {
            for _ in 0..<chunksPerColor {
                chunks.append((color, chunkSize))
            }
        }
        chunks.shuffle()

        // Distribute chunks into filledCount bottles, each with capacity 100 (20 chunks).
        var bottleChunks: [[(color: SandColor, amount: Int)]] = Array(repeating: [], count: filledCount)
        for chunk in chunks {
            // pick a bottle that has space
            var candidates = bottleChunks.indices.filter { bottleChunks[$0].count < chunksPerColor }
            if candidates.isEmpty { break }
            // Prefer bottles that don't have same color on top too often? no, random is fine.
            let chosen = candidates.randomElement()!
            bottleChunks[chosen].append(chunk)
        }

        var result: [Bottle] = bottleChunks.map { chunkList in
            var b = Bottle()
            for c in chunkList {
                b.layers.append(SandLayer(color: c.color, amount: c.amount))
            }
            b.normalize()
            return b
        }

        // Ensure the generated level isn't already solved (very unlikely but possible).
        var attempts = 0
        while result.allSatisfy({ $0.isSolved || $0.isEmpty }) && attempts < 10 {
            result.shuffle()
            // reshuffle chunks
            chunks.shuffle()
            bottleChunks = Array(repeating: [], count: filledCount)
            for chunk in chunks {
                let candidates = bottleChunks.indices.filter { bottleChunks[$0].count < chunksPerColor }
                guard let chosen = candidates.randomElement() else { break }
                bottleChunks[chosen].append(chunk)
            }
            result = bottleChunks.map { chunkList in
                var b = Bottle()
                for c in chunkList {
                    b.layers.append(SandLayer(color: c.color, amount: c.amount))
                }
                b.normalize()
                return b
            }
            attempts += 1
        }

        for _ in 0..<emptyCount {
            result.append(Bottle())
        }

        // Shuffle bottle positions so empty ones aren't always at end
        result.shuffle()
        return result
    }
}
