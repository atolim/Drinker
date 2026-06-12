import SwiftUI
import DesignSystem

public struct CategorySelectionView: View {
    private let selectedCategory: MainCategory?
    private let onSelectCategory: (MainCategory) -> Void
    private let onBack: () -> Void
    
    public init(
        selectedCategory: MainCategory?,
        onSelectCategory: @escaping (MainCategory) -> Void,
        onBack: @escaping () -> Void
    ) {
        self.selectedCategory = selectedCategory
        self.onSelectCategory = onSelectCategory
        self.onBack = onBack
    }
    
    public var body: some View {
        VStack(spacing: DSSpacing.xl) {
            StepHeaderView(title: "어떤 종류의 술이 끌리시나요?", step: 1, onBack: onBack)
            
            Spacer()
            
            // 2x2 Grid for categories
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: DSSpacing.lg) {
                ForEach(MainCategory.allCases) { category in
                    Button(action: {
                        onSelectCategory(category)
                    }) {
                        VStack(spacing: DSSpacing.md) {
                            Text(category.emoji)
                                .font(.system(size: 48))
                                .shadow(radius: 5)
                            
                            Text(category.rawValue)
                                .dsFont(.title2, weight: .bold)
                                .foregroundColor(DSColor.textStrong)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, DSSpacing.xl)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(selectedCategory == category ? DSColor.primary.opacity(0.1) : Color.white.opacity(0.05))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 18)
                                .stroke(selectedCategory == category ? DSColor.primary : DSColor.border.opacity(0.2), lineWidth: 2)
                        )
                    }
                    .buttonStyle(CardButtonStyle())
                }
            }
            
            Spacer()
        }
        .padding(DSSpacing.lg)
    }
}
