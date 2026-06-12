import SwiftUI
import DesignSystem

public struct StepHeaderView: View {
    private let title: String
    private let step: Int
    private let onBack: () -> Void
    
    public init(title: String, step: Int, onBack: @escaping () -> Void) {
        self.title = title
        self.step = step
        self.onBack = onBack
    }
    
    public var body: some View {
        VStack(spacing: DSSpacing.sm) {
            // Navigation Back Button and Progress Indicator
            HStack {
                Button(action: onBack) {
                    HStack(spacing: DSSpacing.xs) {
                        DSIcon.chevronLeft.image
                            .font(.system(size: 16, weight: .bold))
                        Text("이전")
                            .dsFont(.subheadline, weight: .semibold)
                    }
                    .foregroundColor(DSColor.textNeutral)
                    .padding(.vertical, DSSpacing.sm)
                    .padding(.horizontal, DSSpacing.md)
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(10)
                }
                
                Spacer()
                
                // Numeric indicator
                Text("\(step) / 3")
                    .dsFont(.subheadline, weight: .bold)
                    .foregroundColor(DSColor.primary)
                    .padding(.vertical, 4)
                    .padding(.horizontal, 10)
                    .background(DSColor.primary.opacity(0.1))
                    .cornerRadius(8)
            }
            
            // Progress Bar
            DSProgressBar(value: Double(step) / 3.0)
                .frame(height: 6)
                .cornerRadius(3)
                .padding(.vertical, DSSpacing.xs)
            
            // Header title
            VStack(alignment: .leading, spacing: DSSpacing.xs) {
                Text(title)
                    .dsFont(.title1)
                    .foregroundColor(DSColor.textStrong)
                
                Text("가장 끌리는 항목을 터치해 주세요.")
                    .dsFont(.caption)
                    .foregroundColor(DSColor.textMuted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, DSSpacing.sm)
        }
    }
}
