import SwiftUI
import DesignSystem

public struct RandomSpinView: View {
  private let onBackToIntro: () -> Void
  private let onConfirmDecision: () -> Void
  
  @State private var rotationAngle: Double = 0
  @State private var isSpinning = false
  @State private var selectedResult: MainCategory? = nil
  @State private var randomDrink: DrinkProduct? = nil
  @State private var pointerScale: CGFloat = 1.0
  
  // Auxiliary selected sub for display in recommendation card
  @State private var selectedSubCategory: SubCategory? = nil
  
  public init(
    onBackToIntro: @escaping () -> Void,
    onConfirmDecision: @escaping () -> Void
  ) {
    self.onBackToIntro = onBackToIntro
    self.onConfirmDecision = onConfirmDecision
  }
  
  public var body: some View {
    GeometryReader { geometry in
      ScrollView(.vertical, showsIndicators: false) {
        VStack(spacing: DSSpacing.lg) {
          randomSpinHeader
          Spacer()
          randomSpinWheel
          Spacer()
          randomSpinResult
          Spacer()
        }
        .padding(DSSpacing.lg)
        .frame(minHeight: geometry.size.height)
      }
    }
  }
  
  // Header
  private var randomSpinHeader: some View {
    VStack(spacing: DSSpacing.lg) {
      // Navigation Back Button
      HStack {
        Button(action: {
          HapticManager.shared.triggerImpact(.heavy)
          withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
            selectedResult = nil
            randomDrink = nil
            onBackToIntro()
          }
        }) {
          HStack(spacing: DSSpacing.xs) {
            DSIcon.chevronLeft.image
              .font(.system(size: 16, weight: .bold))
            Text("처음으로")
              .dsFont(.subheadline, weight: .semibold)
          }
          .foregroundColor(DSColor.textNeutral)
          .padding(.vertical, DSSpacing.sm)
          .padding(.horizontal, DSSpacing.md)
          .background(Color.white.opacity(0.05))
          .cornerRadius(10)
        }
        Spacer()
      }
      .padding(.horizontal, DSSpacing.lg)
      .padding(.top, DSSpacing.sm)
      
      VStack(spacing: DSSpacing.xxs) {
        Text("무엇을 마실지 고민될 때! 🎲")
          .dsFont(.subheadline, weight: .bold)
          .foregroundColor(selectedResult?.themeColor ?? DSColor.primary)
        
        Text("오늘의 랜덤 주종 룰렛")
          .dsFont(.title1)
          .foregroundColor(DSColor.textStrong)
      }
      .padding(.top, DSSpacing.sm)
    }
  }
  
  // Roulette Wheel
  private var randomSpinWheel: some View {
    ZStack {
      // Outer Glowing Ring
      Circle()
        .stroke(
          LinearGradient(
            colors: [
              selectedResult?.themeColor ?? DSColor.primary,
              selectedResult?.themeColor.opacity(0.6) ?? DSColor.secondary,
              selectedResult?.themeColor ?? DSColor.primary
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
          ),
          lineWidth: 6
        )
        .frame(width: 280, height: 280)
        .shadow(color: (selectedResult?.themeColor ?? DSColor.primary).opacity(0.4), radius: 15)
        .background(Circle().fill(Color.white.opacity(0.02)))
      
      // Bulbs on outer rim
      let step = Int(rotationAngle / 30.0)
      ForEach(0..<12) { i in
        let isOn = isSpinning && i % 2 == step % 2
        Circle()
          .fill(
            isSpinning
            ? (isOn ? Color.yellow : Color.white.opacity(0.7))
            : (selectedResult != nil ? selectedResult!.themeColor : Color.white.opacity(0.7))
          )
          .frame(width: 6, height: 6)
          .offset(y: -136)
          .rotationEffect(Angle(degrees: Double(i) * 30.0))
      }
      
      // The Spinning Wheel
      ZStack {
        let categories = MainCategory.allCases
        ForEach(0..<categories.count, id: \.self) { index in
          let category = categories[index]
          let startAngle = Double(index) * 90.0
          let endAngle = startAngle + 90.0
          
          WheelSegmentShape(
            startAngle: Angle(degrees: startAngle),
            endAngle: Angle(degrees: endAngle)
          )
          .fill(segmentGradient(for: category))
          
          VStack(spacing: 4) {
            Text(category.emoji)
              .font(.system(size: 32))
            Text(category.rawValue)
              .dsFont(.subheadline, weight: .bold)
              .foregroundColor(DSColor.textStrong)
          }
          .offset(y: -75)
          .rotationEffect(Angle(degrees: startAngle - 225.0))
        }
      }
      .frame(width: 260, height: 260)
      .clipShape(Circle())
      .rotationEffect(Angle(degrees: rotationAngle))
      
      // Central Hub Button
      Button(action: {
        if !isSpinning {
          HapticManager.shared.triggerImpact(.heavy)
          spinWheel()
        }
      }) {
        ZStack {
          Circle()
            .fill(Color.white.opacity(0.05))
            .background(VisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark)).clipShape(Circle()))
            .frame(width: 80, height: 80)
            .overlay(
              Circle()
                .stroke((selectedResult?.themeColor.opacity(0.6) ?? DSColor.border.opacity(0.4)), lineWidth: 1.5)
            )
          
          VStack(spacing: 2) {
            if isSpinning {
              Text("🎰")
                .font(.system(size: 24))
                .modifier(PulseEffect())
            } else {
              Text("🎲")
                .font(.system(size: 24))
              Text("돌리기")
                .dsFont(.caption2, weight: .bold)
                .foregroundColor(DSColor.textStrong)
            }
          }
        }
      }
      .disabled(isSpinning)
      .buttonStyle(CardButtonStyle())
      
      // Top Pointer Indicator
      Image(systemName: "triangle.fill")
        .resizable()
        .foregroundColor(selectedResult?.themeColor ?? .yellow)
        .frame(width: 24, height: 20)
        .rotationEffect(Angle(degrees: 180)) // point down
        .offset(y: -145)
        .shadow(radius: 4)
        .scaleEffect(pointerScale)
    }
    .padding(.vertical, DSSpacing.xl)
  }
  
  // Spin Result Details
  @ViewBuilder
  private var randomSpinResult: some View {
    if let result = selectedResult, let recommendation = randomDrink {
      VStack(spacing: DSSpacing.md) {
        Text("오늘 밤 당신의 주종은: \(result.rawValue) \(result.emoji)")
          .dsFont(.title2, weight: .bold)
          .foregroundColor(result.themeColor)
          .transition(.scale.combined(with: .opacity))
        
        // Product recommendation card
        VStack(spacing: DSSpacing.md) {
          HStack(spacing: DSSpacing.md) {
            Text(recommendation.emoji)
              .font(.system(size: 48))
              .padding(DSSpacing.sm)
              .background(Color.white.opacity(0.06))
              .cornerRadius(12)
            
            VStack(alignment: .leading, spacing: 4) {
              Text(recommendation.brand)
                .dsFont(.title3, weight: .bold)
                .foregroundColor(DSColor.textStrong)
              
              HStack(spacing: DSSpacing.xs) {
                // Custom badge with category theme color
                Text(result.rawValue)
                  .dsFont(.caption2, weight: .semibold)
                  .padding(.vertical, 2)
                  .padding(.horizontal, 6)
                  .background(result.themeColor.opacity(0.12))
                  .foregroundColor(result.themeColor)
                  .clipShape(Capsule())
                
                if let sub = selectedSubCategory {
                  DSBadge(sub.rawValue, variant: .outline, customColor: result.themeColor, size: .small)
                }
              }
            }
            Spacer()
          }
          
          DSDivider()
          
          Text(recommendation.comment)
            .dsFont(.callout)
            .foregroundColor(DSColor.textNeutral)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(DSSpacing.md)
        .background(Color.white.opacity(0.04))
        .cornerRadius(16)
        .overlay(
          RoundedRectangle(cornerRadius: 16)
            .stroke(result.themeColor.opacity(0.35), lineWidth: 1.5)
        )
        .padding(.horizontal, DSSpacing.lg)
        .transition(.move(edge: .bottom).combined(with: .opacity))
        
        HStack(spacing: DSSpacing.md) {
          Button(action: {
            HapticManager.shared.triggerNotification(.success)
            onConfirmDecision()
          }) {
            Text("이걸로 결정! 🎉")
              .dsFont(.subheadline, weight: .semibold)
              .foregroundColor(.white)
              .padding(.vertical, 12)
              .padding(.horizontal, 18)
              .background(
                LinearGradient(
                  colors: [result.themeColor, result.themeColor.opacity(0.8)],
                  startPoint: .topLeading,
                  endPoint: .bottomTrailing
                )
              )
              .cornerRadius(8)
              .shadow(color: result.themeColor.opacity(0.3), radius: 6, x: 0, y: 3)
          }
          
          DSButton(
            "다시 돌리기 🔄",
            variant: .outline,
            color: .neutral,
            size: .medium
          ) {
            HapticManager.shared.triggerImpact(.heavy)
            spinWheel()
          }
        }
      }
      .transition(.opacity)
    } else {
      VStack {
        Text(isSpinning ? "두구두구... 과연 오늘 밤 당신의 잔은?" : "버튼을 눌러 룰렛을 돌려보세요!")
          .dsFont(.body, weight: .medium)
          .foregroundColor(DSColor.textNeutral)
          .multilineTextAlignment(.center)
          .padding(.bottom, DSSpacing.lg)
      }
      .frame(height: 120) // fixed height to avoid layout jump
    }
  }
  
  private func segmentGradient(for category: MainCategory) -> LinearGradient {
    let themeColor = category.themeColor
    return LinearGradient(
      colors: [themeColor.opacity(0.45), themeColor.opacity(0.2)],
      startPoint: .topLeading,
      endPoint: .bottomTrailing
    )
  }
  
  private func spinWheel() {
    guard !isSpinning else { return }
    
    isSpinning = true
    selectedResult = nil
    randomDrink = nil
    
    let categories = MainCategory.allCases
    let targetIndex = Int.random(in: 0..<categories.count)
    let targetCategory = categories[targetIndex]
    
    let targetCenterAngle = Double(targetIndex) * 90.0 + 45.0
    let targetRotation = 270.0 - targetCenterAngle
    
    let currentNormalized = rotationAngle.truncatingRemainder(dividingBy: 360)
    let additionalRotation = (targetRotation - currentNormalized + 360).truncatingRemainder(dividingBy: 360)
    
    // Spin 6 full rotations (2160 degrees) + additional rotation to land on target
    let spinAmount = 2160.0 + additionalRotation
    let newAngle = rotationAngle + spinAmount
    
    // Simulate pointer ticking while spinning by rapidly changing pointerScale
    var delay: Double = 0.05
    var timerCount = 0
    func tickPointer() {
      guard isSpinning else { return }
      pointerScale = 1.3
      withAnimation(.easeOut(duration: 0.1)) {
        pointerScale = 1.0
      }
      HapticManager.shared.triggerSelection()
      timerCount += 1
      if timerCount < 40 {
        delay = delay * 1.08 // slow down ticks
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
          tickPointer()
        }
      }
    }
    tickPointer()
    
    withAnimation(.timingCurve(0.15, 0.85, 0.35, 1.0, duration: 4.0)) {
      rotationAngle = newAngle
    }
    
    DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
      let subOptions = SubCategory.options(for: targetCategory)
      let randomSub = subOptions.randomElement()!
      let randomSit = Situation.allCases.randomElement()!
      let recommendation = DrinkProduct.getRecommendation(main: targetCategory, sub: randomSub, situation: randomSit)
      
      withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
        selectedResult = targetCategory
        selectedSubCategory = randomSub
        randomDrink = recommendation
        isSpinning = false
        pointerScale = 1.0
      }
      
      HapticManager.shared.triggerNotification(.success)
      
      withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
        pointerScale = 1.4
      }
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
        withAnimation {
          pointerScale = 1.0
        }
      }
    }
  }
}

// MARK: - Wheel Segment custom shape
public struct WheelSegmentShape: Shape {
  let startAngle: Angle
  let endAngle: Angle
  
  public init(startAngle: Angle, endAngle: Angle) {
    self.startAngle = startAngle
    self.endAngle = endAngle
  }
  
  public func path(in rect: CGRect) -> Path {
    var path = Path()
    let center = CGPoint(x: rect.midX, y: rect.midY)
    let radius = min(rect.width, rect.height) / 2
    path.move(to: center)
    path.addArc(center: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: false)
    path.closeSubpath()
    return path
  }
}
