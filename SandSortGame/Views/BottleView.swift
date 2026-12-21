import SwiftUI

struct BottleView: View {
    let bottle: Bottle
    let isSelected: Bool
    let isTargetHint: Bool
    let onTap: () -> Void

    private let bottleWidth: CGFloat = 64
    private let bottleHeight: CGFloat = 220
    private let cornerRadius: CGFloat = 18

    var body: some View {
        VStack(spacing: 6) {
            ZStack(alignment: .bottom) {
                // Glass outline
                BottleShape()
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.25), Color.white.opacity(0.08)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: bottleWidth, height: bottleHeight)

                // Sand layers
                VStack(spacing: 0) {
                    Spacer(minLength: 0)
                    // Render top-to-bottom so the last array item (top layer) appears at the top of the sand
                    ForEach(Array(bottle.layers.reversed().enumerated()), id: \.element.id) { _, layer in
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        layer.color.color.opacity(0.95),
                                        layer.color.color,
                                        layer.color.color.opacity(0.85)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(height: heightFor(amount: layer.amount))
                            .overlay(alignment: .top) {
                                // subtle grain highlight line
                                Rectangle()
                                    .fill(Color.white.opacity(0.18))
                                    .frame(height: 1)
                            }
                    }
                }
                .frame(width: bottleWidth - 8, height: bottleHeight - 10)
                .clipShape(BottleInnerShape())
                .padding(.bottom, 5)

                // Glass shine
                BottleShape()
                    .stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.9), Color.white.opacity(0.2), Color.white.opacity(0.5)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 2
                    )
                    .frame(width: bottleWidth, height: bottleHeight)

                // Left highlight
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.white.opacity(0.25))
                    .frame(width: 4, height: bottleHeight - 50)
                    .offset(x: -20, y: -10)

                // Neck
                BottleNeck()
                    .stroke(Color.white.opacity(0.7), lineWidth: 2)
                    .frame(width: bottleWidth, height: bottleHeight)
            }
            .frame(width: bottleWidth, height: bottleHeight)
            .offset(y: isSelected ? -18 : 0)
            .shadow(color: isSelected ? Color.yellow.opacity(0.7) : Color.black.opacity(0.25),
                    radius: isSelected ? 12 : 4, x: 0, y: isSelected ? 8 : 4)
            .animation(.spring(response: 0.28, dampingFraction: 0.7), value: isSelected)
            .onTapGesture { onTap() }

            // Small label / status dot
            Circle()
                .fill(bottle.isSolved ? Color.green : (bottle.isEmpty ? Color.white.opacity(0.2) : Color.white.opacity(0.0)))
                .frame(width: 8, height: 8)
        }
    }

    private func heightFor(amount: Int) -> CGFloat {
        let innerHeight = bottleHeight - 16
        return CGFloat(amount) / 100.0 * innerHeight
    }
}

// Outer bottle silhouette
struct BottleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width
        let h = rect.height
        let neckW = w * 0.45
        let neckH = h * 0.10
        let shoulderY = neckH + h * 0.06
        let leftNeck = (w - neckW) / 2
        let rightNeck = leftNeck + neckW
        let r: CGFloat = 14

        p.move(to: CGPoint(x: leftNeck, y: 0))
        p.addLine(to: CGPoint(x: leftNeck, y: neckH))
        p.addQuadCurve(to: CGPoint(x: 0, y: shoulderY), control: CGPoint(x: leftNeck, y: shoulderY - 5))
        p.addLine(to: CGPoint(x: 0, y: h - r))
        p.addQuadCurve(to: CGPoint(x: r, y: h), control: CGPoint(x: 0, y: h))
        p.addLine(to: CGPoint(x: w - r, y: h))
        p.addQuadCurve(to: CGPoint(x: w, y: h - r), control: CGPoint(x: w, y: h))
        p.addLine(to: CGPoint(x: w, y: shoulderY))
        p.addQuadCurve(to: CGPoint(x: rightNeck, y: neckH), control: CGPoint(x: rightNeck, y: shoulderY - 5))
        p.addLine(to: CGPoint(x: rightNeck, y: 0))
        p.closeSubpath()
        return p
    }
}

// Inner shape for clipping sand (slightly inset)
struct BottleInnerShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width
        let h = rect.height
        let r: CGFloat = 12
        let shoulderInset: CGFloat = 4

        p.move(to: CGPoint(x: shoulderInset, y: 0))
        p.addLine(to: CGPoint(x: shoulderInset, y: h - r))
        p.addQuadCurve(to: CGPoint(x: shoulderInset + r, y: h), control: CGPoint(x: shoulderInset, y: h))
        p.addLine(to: CGPoint(x: w - shoulderInset - r, y: h))
        p.addQuadCurve(to: CGPoint(x: w - shoulderInset, y: h - r), control: CGPoint(x: w - shoulderInset, y: h))
        p.addLine(to: CGPoint(x: w - shoulderInset, y: 0))
        p.closeSubpath()
        return p
    }
}

struct BottleNeck: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width
        let h = rect.height
        let neckW = w * 0.45
        let neckH = h * 0.10
        let leftNeck = (w - neckW) / 2
        let rightNeck = leftNeck + neckW
        let lip: CGFloat = 3

        // lip
        p.move(to: CGPoint(x: leftNeck - lip, y: 0))
        p.addLine(to: CGPoint(x: rightNeck + lip, y: 0))
        p.move(to: CGPoint(x: leftNeck, y: 0))
        p.addLine(to: CGPoint(x: leftNeck, y: neckH))
        p.move(to: CGPoint(x: rightNeck, y: 0))
        p.addLine(to: CGPoint(x: rightNeck, y: neckH))
        return p
    }
}

#Preview {
    ZStack {
        Color(red: 0.12, green: 0.14, blue: 0.22).ignoresSafeArea()
        HStack {
            BottleView(
                bottle: {
                    var b = Bottle()
                    b.layers = [
                        SandLayer(color: .blue, amount: 40),
                        SandLayer(color: .yellow, amount: 20),
                        SandLayer(color: .pink, amount: 10),
                        SandLayer(color: .red, amount: 30)
                    ]
                    return b
                }(),
                isSelected: false,
                isTargetHint: false,
                onTap: {}
            )
            BottleView(
                bottle: {
                    var b = Bottle()
                    b.layers = [SandLayer(color: .blue, amount: 100)]
                    return b
                }(),
                isSelected: true,
                isTargetHint: false,
                onTap: {}
            )
        }
    }
}
