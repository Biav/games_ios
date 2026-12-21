import Foundation

struct SandLayer: Identifiable, Equatable {
    let id = UUID()
    let color: SandColor
    var amount: Int // percentage units (0...100 total per bottle)

    static func == (lhs: SandLayer, rhs: SandLayer) -> Bool {
        lhs.id == rhs.id && lhs.color == rhs.color && lhs.amount == rhs.amount
    }
}

struct Bottle: Identifiable, Equatable {
    let id = UUID()
    var layers: [SandLayer] = [] // bottom -> top
    let capacity: Int = 100

    var used: Int { layers.reduce(0) { $0 + $1.amount } }
    var freeSpace: Int { max(0, capacity - used) }
    var isEmpty: Bool { used == 0 }
    var isFull: Bool { used == capacity }
    var topLayer: SandLayer? { layers.last }

    /// Bottle is solved when it's full and only one color exists.
    var isSolved: Bool {
        guard isFull else { return false }
        let colors = Set(layers.map { $0.color })
        return colors.count == 1
    }

    var isUniform: Bool {
        let colors = Set(layers.map { $0.color })
        return colors.count <= 1
    }

    mutating func normalize() {
        // Merge adjacent same-color layers and drop empty layers.
        var merged: [SandLayer] = []
        for layer in layers {
            guard layer.amount > 0 else { continue }
            if let last = merged.last, last.color == layer.color {
                merged[merged.count - 1].amount += layer.amount
            } else {
                merged.append(layer)
            }
        }
        layers = merged
    }
}
