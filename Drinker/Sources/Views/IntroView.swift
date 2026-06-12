import SwiftUI
import DesignSystem

public struct IntroView: View {
    private let onStartFlow: () -> Void
    private let onStartRandom: () -> Void
    
    public init(onStartFlow: @escaping () -> Void, onStartRandom: @escaping () -> Void) {
        self.onStartFlow = onStartFlow
        self.onStartRandom = onStartRandom
    }
    
    public var body: some View {
        VStack(spacing: DSSpacing.xxl) {
            Spacer()
            
            // Aesthetic Glassmorphic Glass Container
            ZStack {
                Circle()
                    .fill(DSColor.primary.opacity(0.15))
                    .frame(width: 200, height: 200)
                    .blur(radius: 20)
                
                VStack(spacing: DSSpacing.md) {
                    Text("🍾")
                        .font(.system(size: 72))
                        .shadow(radius: 10)
                        .scaleEffect(1.0)
                        .modifier(PulseEffect())
                    
                    Text("오늘 뭐 마시지?")
                        .dsFont(.hero)
                        .foregroundColor(DSColor.textStrong)
                }
                .padding(DSSpacing.xxl)
//                .background(
//                    RoundedRectangle(cornerRadius: 24)
//                        .fill(Color.white.opacity(0.05))
//                        .background(VisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark)))
//                )
//                .overlay(
//                    RoundedRectangle(cornerRadius: 24)
//                        .stroke(DSColor.border.opacity(0.3), lineWidth: 1)
//                )
            }
            
            VStack(spacing: DSSpacing.sm) {
                Text("오늘 밤, 당신의 잔을 채울 술은?")
                    .dsFont(.title2, weight: .bold)
                    .foregroundColor(DSColor.textStrong)
                    .multilineTextAlignment(.center)
                
                Text("딱 3번의 터치로 당신의 취향과 상황에 맞는\n최적의 주종과 제품을 추천해 드립니다.")
                    .dsFont(.callout)
                    .foregroundColor(DSColor.textMuted)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            
            Spacer()
            
            VStack(spacing: DSSpacing.md) {
                DSButton(
                    "내 취향 찾기 시작 🍾",
                    variant: .gradient,
                    color: .primary,
                    size: .large
                ) {
                    onStartFlow()
                }
                
                DSButton(
                    "랜덤으로 주종 고르기 🎲",
                    variant: .outline,
                    color: .neutral,
                    size: .large
                ) {
                    onStartRandom()
                }
            }
            .padding(.horizontal, DSSpacing.xl)
            .padding(.bottom, DSSpacing.xl)
        }
        .padding(DSSpacing.lg)
    }
}
