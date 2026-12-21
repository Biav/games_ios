import SwiftUI

struct ContentView: View {
    @StateObject private var game = GameModel(bottleCount: 8, colorCount: 6)

    private let columns = [
        GridItem(.adaptive(minimum: 72, maximum: 90), spacing: 14)
    ]

    var body: some View {
        ZStack {
            background

            VStack(spacing: 18) {
                header

                statusBar

                bottlesGrid

                controls

                Spacer(minLength: 8)
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 12)

            if game.isComplete {
                winOverlay
            }
        }
    }

    private var background: some View {
        LinearGradient(
            colors: [
                Color(red: 0.10, green: 0.12, blue: 0.22),
                Color(red: 0.18, green: 0.16, blue: 0.32),
                Color(red: 0.10, green: 0.20, blue: 0.28)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }

    private var header: some View {
        VStack(spacing: 6) {
            Text("Sand Sort")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            Text("Organize as cores em cada garrafa")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.75))
        }
        .padding(.top, 8)
    }

    private var statusBar: some View {
        HStack(spacing: 16) {
            Label("\(game.moves) movimentos", systemImage: "arrow.left.arrow.right")
                .font(.subheadline.weight(.medium))
                .foregroundColor(.white.opacity(0.9))

            Spacer()

            Text("\(solvedCount)/\(game.colorCount) completas")
                .font(.subheadline.weight(.medium))
                .foregroundColor(.white.opacity(0.9))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color.white.opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var solvedCount: Int {
        game.bottles.filter { $0.isSolved }.count
    }

    private var bottlesGrid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 22) {
                ForEach(Array(game.bottles.enumerated()), id: \.element.id) { index, bottle in
                    BottleView(
                        bottle: bottle,
                        isSelected: game.selectedIndex == index,
                        isTargetHint: false,
                        onTap: { game.selectBottle(at: index) }
                    )
                }
            }
            .padding(.vertical, 20)
            .padding(.horizontal, 4)
        }
        .frame(maxHeight: 520)
    }

    private var controls: some View {
        VStack(spacing: 12) {
            Text(game.statusMessage)
                .font(.footnote)
                .foregroundColor(.white.opacity(0.8))
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
                .padding(.vertical, 4)

            HStack(spacing: 14) {
                Button {
                    game.undo()
                } label: {
                    Label("Desfazer", systemImage: "arrow.uturn.backward")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.bordered)
                .tint(.white.opacity(0.85))
                .disabled(game.moves == 0)

                Button {
                    withAnimation(.easeInOut) {
                        game.newGame()
                    }
                } label: {
                    Label("Novo jogo", systemImage: "shuffle")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color(red: 0.45, green: 0.35, blue: 0.95))
            }
        }
    }

    private var winOverlay: some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea()
            VStack(spacing: 18) {
                Image(systemName: "sparkles")
                    .font(.system(size: 44))
                    .foregroundColor(.yellow)
                Text("Parabéns!")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("Você organizou todas as garrafas em \(game.moves) movimentos.")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                Button {
                    withAnimation {
                        game.newGame()
                    }
                } label: {
                    Text("Jogar de novo")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 14)
                        .background(Color(red: 0.45, green: 0.35, blue: 0.95))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .padding(.top, 6)
            }
            .padding(28)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(radius: 20)
            .padding(32)
        }
        .transition(.opacity.combined(with: .scale))
    }
}

#Preview {
    ContentView()
}
