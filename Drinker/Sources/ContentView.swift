import SwiftUI
import DesignSystem

// MARK: - App State Machine
public enum AppState: Equatable {
    case intro
    case step1 // Main Category
    case step2 // Sub Category
    case step3 // Situation (TPO)
    case result
    case randomSpin // Random category roulette
}

// MARK: - Confetti Particle Model
public struct ConfettiParticle: Identifiable {
    public let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var color: Color
    var size: CGFloat
    var speedY: CGFloat
    var speedX: CGFloat
    var angle: Double
    var spin: Double
}

public struct ContentView: View {
    // Navigation path managing the navigation stack
    @State private var path: [AppState] = []
    
    // User selections
    @State private var selectedMainCategory: MainCategory? = nil
    @State private var selectedSubCategory: SubCategory? = nil
    @State private var selectedSituation: Situation? = nil
    
    // Confetti animation control
    @State private var showConfetti = false
    @State private var confettiParticles: [ConfettiParticle] = []
    
    // Colors for confetti
    private let confettiColors: [Color] = [
        .red, .blue, .green, .yellow, .pink, .purple, .orange, .mint, .cyan
    ]
    
    public init() {}
    
    public var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                // Main Background - Gradient integrating DSColors
                LinearGradient(
                    gradient: Gradient(colors: [
                        DSColor.backgroundDefault,
                        DSColor.backgroundSecondary.opacity(0.8)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                IntroView(
                    onStartFlow: {
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                            path.append(.step1)
                        }
                    },
                    onStartRandom: {
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                            path.append(.randomSpin)
                        }
                    }
                )
            }
            .navigationDestination(for: AppState.self) { state in
                ZStack {
                    LinearGradient(
                        gradient: Gradient(colors: [
                            DSColor.backgroundDefault,
                            DSColor.backgroundSecondary.opacity(0.8)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .ignoresSafeArea()
                    
                    switch state {
                    case .intro:
                        EmptyView()
                        
                    case .step1:
                        CategorySelectionView(
                            selectedCategory: selectedMainCategory,
                            onSelectCategory: { category in
                                selectedMainCategory = category
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                                    path.append(.step2)
                                }
                            },
                            onBack: {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                                    if !path.isEmpty {
                                        path.removeLast()
                                    }
                                }
                            }
                        )
                        .navigationBarBackButtonHidden(true)
                        
                    case .step2:
                        if let mainCategory = selectedMainCategory {
                            SubcategorySelectionView(
                                mainCategory: mainCategory,
                                selectedSubCategory: selectedSubCategory,
                                onSelectSubCategory: { subCategory in
                                    selectedSubCategory = subCategory
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                                        path.append(.step3)
                                    }
                                },
                                onBack: {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                                        if !path.isEmpty {
                                            path.removeLast()
                                        }
                                    }
                                }
                            )
                            .navigationBarBackButtonHidden(true)
                        } else {
                            EmptyView()
                        }
                        
                    case .step3:
                        SituationSelectionView(
                            selectedSituation: selectedSituation,
                            onSelectSituation: { situation in
                                selectedSituation = situation
                                withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                                    path.append(.result)
                                }
                            },
                            onBack: {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                                    if !path.isEmpty {
                                        path.removeLast()
                                    }
                                }
                            }
                        )
                        .navigationBarBackButtonHidden(true)
                        
                    case .result:
                        if let main = selectedMainCategory,
                           let sub = selectedSubCategory,
                           let sit = selectedSituation {
                            ResultView(
                                mainCategory: main,
                                subCategory: sub,
                                situation: sit,
                                onConfirmDecision: {
                                    triggerConfetti()
                                },
                                onReset: {
                                    resetSelection()
                                }
                            )
                            .navigationBarBackButtonHidden(true)
                        } else {
                            EmptyView()
                        }
                        
                    case .randomSpin:
                        RandomSpinView(
                            onBackToIntro: {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                                    if !path.isEmpty {
                                        path.removeLast()
                                    }
                                }
                            },
                            onConfirmDecision: {
                                triggerConfetti()
                            }
                        )
                        .navigationBarBackButtonHidden(true)
                    }
                }
            }
        }
        .overlay(
            Group {
                if showConfetti {
                    confettiTimelineView
                }
            }
        )
    }
    
    // MARK: - Confetti Emitter Logic
    
    private var confettiTimelineView: some View {
        TimelineView(.animation) { timeline in
            GeometryReader { geo in
                Canvas { context, size in
                    for particle in confettiParticles {
                        var path = Path()
                        let rect = CGRect(x: particle.x, y: particle.y, width: particle.size, height: particle.size * 0.6)
                        path.addRect(rect)
                        
                        var resolved = context
                        resolved.translateBy(x: rect.midX, y: rect.midY)
                        resolved.rotate(by: Angle(degrees: particle.angle))
                        resolved.translateBy(x: -rect.midX, y: -rect.midY)
                        resolved.fill(path, with: .color(particle.color))
                    }
                }
                .onAppear {
                    if confettiParticles.isEmpty {
                        spawnConfetti(width: geo.size.width)
                    }
                }
                .onChange(of: timeline.date) { _, _ in
                    updateConfetti(width: geo.size.width, height: geo.size.height)
                }
            }
            .ignoresSafeArea()
        }
    }
    
    private func triggerConfetti() {
        confettiParticles.removeAll()
        showConfetti = true
        // Automatically hide confetti after 4 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            withAnimation(.easeOut(duration: 0.5)) {
                showConfetti = false
            }
        }
    }
    
    private func spawnConfetti(width: CGFloat) {
        for _ in 0..<120 {
            confettiParticles.append(ConfettiParticle(
                x: CGFloat.random(in: 0...width),
                y: CGFloat.random(in: -100...0),
                color: confettiColors.randomElement() ?? .blue,
                size: CGFloat.random(in: 8...16),
                speedY: CGFloat.random(in: 4...9),
                speedX: CGFloat.random(in: -1.5...1.5),
                angle: Double.random(in: 0...360),
                spin: Double.random(in: 2...8)
            ))
        }
    }
    
    private func updateConfetti(width: CGFloat, height: CGFloat) {
        for i in 0..<confettiParticles.count {
            confettiParticles[i].y += confettiParticles[i].speedY
            confettiParticles[i].x += confettiParticles[i].speedX
            confettiParticles[i].angle += confettiParticles[i].spin
            
            // Loop particles back to top if they fall off screen
            if confettiParticles[i].y > height {
                confettiParticles[i].y = CGFloat.random(in: -50...0)
                confettiParticles[i].x = CGFloat.random(in: 0...width)
            }
        }
    }
    
    // MARK: - Helpers
    
    private func resetSelection() {
        withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
            selectedMainCategory = nil
            selectedSubCategory = nil
            selectedSituation = nil
            path.removeAll()
        }
    }
}

#Preview {
    ContentView()
}
