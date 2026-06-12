import SwiftUI
import DesignSystem

public struct SituationSelectionView: View {
    private let selectedSituation: Situation?
    private let onSelectSituation: (Situation) -> Void
    private let onBack: () -> Void
    
    public init(
        selectedSituation: Situation?,
        onSelectSituation: @escaping (Situation) -> Void,
        onBack: @escaping () -> Void
    ) {
        self.selectedSituation = selectedSituation
        self.onSelectSituation = onSelectSituation
        self.onBack = onBack
    }
    
    public var body: some View {
        VStack(spacing: DSSpacing.xl) {
            StepHeaderView(title: "현재 어떤 상황에서 드시나요?", step: 3, onBack: onBack)
            
            Spacer()
            
            VStack(spacing: DSSpacing.md) {
                ForEach(Situation.allCases) { situation in
                    Button(action: {
                        onSelectSituation(situation)
                    }) {
                        HStack(spacing: DSSpacing.lg) {
                            Text(situation.emoji)
                                .font(.system(size: 32))
                                .padding(DSSpacing.sm)
                                .background(Color.white.opacity(0.08))
                                .cornerRadius(12)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(situation.rawValue)
                                    .dsFont(.body, weight: .bold)
                                    .foregroundColor(DSColor.textStrong)
                                
                                Text(subtitleForSituation(situation))
                                    .dsFont(.caption)
                                    .foregroundColor(DSColor.textMuted)
                            }
                            
                            Spacer()
                        }
                        .padding(DSSpacing.md)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(selectedSituation == situation ? DSColor.primary.opacity(0.1) : Color.white.opacity(0.05))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(selectedSituation == situation ? DSColor.primary : DSColor.border.opacity(0.2), lineWidth: 1.5)
                        )
                    }
                    .buttonStyle(CardButtonStyle())
                }
            }
            
            Spacer()
        }
        .padding(DSSpacing.lg)
    }
    
    private func subtitleForSituation(_ situation: Situation) -> String {
        switch situation {
        case .food:
            return "치킨, 피자, 삼겹살 등 기름진 안주와 환상적인 조화"
        case .solo:
            return "하루 끝 차분하게 온전히 쉼을 느낄 수 있는 궁합"
        case .party:
            return "친구들과의 흥겨운 순간을 빛내주는 유쾌한 술"
        }
    }
}
