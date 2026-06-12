import SwiftUI
import DesignSystem

public struct ResultView: View {
    private let mainCategory: MainCategory
    private let subCategory: SubCategory
    private let situation: Situation
    private let onConfirmDecision: () -> Void
    private let onReset: () -> Void
    
    public init(
        mainCategory: MainCategory,
        subCategory: SubCategory,
        situation: Situation,
        onConfirmDecision: @escaping () -> Void,
        onReset: @escaping () -> Void
    ) {
        self.mainCategory = mainCategory
        self.subCategory = subCategory
        self.situation = situation
        self.onConfirmDecision = onConfirmDecision
        self.onReset = onReset
    }
    
    public var body: some View {
        let recommendation = DrinkProduct.getRecommendation(main: mainCategory, sub: subCategory, situation: situation)
        let themeColor = mainCategory.themeColor
        
        return VStack(spacing: DSSpacing.lg) {
            // Header
            VStack(spacing: DSSpacing.xxs) {
                Text("오늘 밤 당신을 위한 완벽한 추천! 🎉")
                    .dsFont(.subheadline, weight: .bold)
                    .foregroundColor(themeColor)
                
                Text("오늘의 잔을 결정하세요")
                    .dsFont(.title1)
                    .foregroundColor(DSColor.textStrong)
            }
            .padding(.top, DSSpacing.lg)
            
            Spacer()
            
            // Result Card
            VStack(spacing: DSSpacing.lg) {
                // Glow Drink Badge Placeholder
                ZStack {
                    Circle()
                        .fill(themeColor.opacity(0.25))
                        .frame(width: 140, height: 140)
                        .blur(radius: 15)
                    
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.12),
                                    Color.white.opacity(0.02)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 130, height: 130)
                        .overlay(
                            Circle()
                                .stroke(
                                    LinearGradient(
                                        colors: [
                                            themeColor.opacity(0.8),
                                            themeColor.opacity(0.2)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 2
                                )
                        )
                    
                    Text(recommendation.emoji)
                        .font(.system(size: 64))
                        .shadow(color: themeColor.opacity(0.5), radius: 10, x: 0, y: 5)
                }
                .padding(.top, DSSpacing.md)
                
                // Product Details
                VStack(spacing: DSSpacing.xs) {
                    Text(recommendation.brand)
                        .dsFont(.hero)
                        .foregroundColor(DSColor.textStrong)
                        .multilineTextAlignment(.center)
                    
                    HStack(spacing: DSSpacing.xs) {
                        // Custom badge with category theme color
                        Text(mainCategory.rawValue)
                            .dsFont(.caption, weight: .semibold)
                            .padding(.vertical, 4)
                            .padding(.horizontal, 8)
                            .background(themeColor.opacity(0.12))
                            .foregroundColor(themeColor)
                            .clipShape(Capsule())
                        
                      DSBadge(subCategory.rawValue, variant: .outline, customColor: mainCategory.themeColor)
                    }
                }
                
                DSDivider(color: Color.white.opacity(0.1))
                    .padding(.horizontal, DSSpacing.lg)
    
                // Match Comment Card
                VStack(spacing: DSSpacing.xs) {
                    HStack(spacing: DSSpacing.xs) {
                        Text(situation.emoji)
                        Text(situation.rawValue)
                            .dsFont(.subheadline, weight: .bold)
                            .foregroundColor(themeColor)
                    }
                    
                    Text(recommendation.comment)
                        .dsFont(.body)
                        .foregroundColor(DSColor.textNeutral)
                        .lineSpacing(6)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, DSSpacing.lg)
                .padding(.bottom, DSSpacing.lg)
            }
            .background(Color.black)
            .clipShape(RoundedRectangle(cornerRadius: 28))
            .overlay(
                RoundedRectangle(cornerRadius: 28)
                    .stroke(themeColor, lineWidth: 1.5)
            )
            .shadow(color: themeColor.opacity(0.35), radius: 20, x: 0, y: 0)
            .padding(.horizontal, DSSpacing.md)
            
            Spacer()
            
            // Buttons
            VStack(spacing: DSSpacing.md) {
                Button(action: {
                    HapticManager.shared.triggerNotification(.success)
                    onConfirmDecision()
                }) {
                    Text("이걸로 결정! 🎉")
                        .dsFont(.body, weight: .semibold)
                        .foregroundColor(.white)
                        .padding(.vertical, 16)
                        .frame(maxWidth: .infinity)
                        .background(
                            LinearGradient(
                                colors: [themeColor, themeColor.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .cornerRadius(10)
                        .shadow(color: themeColor.opacity(0.3), radius: 8, x: 0, y: 4)
                }
                
                DSButton(
                    "다시 고르기 🔄",
                    variant: .outline,
                    color: .neutral,
                    size: .large
                ) {
                    HapticManager.shared.triggerImpact(.medium)
                    onReset()
                }
            }
            .padding(.horizontal, DSSpacing.xl)
            .padding(.bottom, DSSpacing.xl)
        }
        .padding(DSSpacing.lg)
    }
}
