import SwiftUI
import DesignSystem

public struct SubcategorySelectionView: View {
    private let mainCategory: MainCategory
    private let selectedSubCategory: SubCategory?
    private let onSelectSubCategory: (SubCategory) -> Void
    private let onBack: () -> Void
    
    public init(
        mainCategory: MainCategory,
        selectedSubCategory: SubCategory?,
        onSelectSubCategory: @escaping (SubCategory) -> Void,
        onBack: @escaping () -> Void
    ) {
        self.mainCategory = mainCategory
        self.selectedSubCategory = selectedSubCategory
        self.onSelectSubCategory = onSelectSubCategory
        self.onBack = onBack
    }
    
    public var body: some View {
        VStack(spacing: DSSpacing.xl) {
            StepHeaderView(title: "원하는 스타일을 골라보세요.", step: 2, onBack: onBack)
            
            Spacer()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: DSSpacing.md) {
                    ForEach(SubCategory.options(for: mainCategory)) { subCategory in
                        Button(action: {
                            onSelectSubCategory(subCategory)
                        }) {
                            HStack {
                                VStack(alignment: .leading, spacing: DSSpacing.xxs) {
                                    Text(subCategory.rawValue)
                                        .dsFont(.title3, weight: .bold)
                                        .foregroundColor(DSColor.textStrong)
                                }
                                
                                Spacer()
                                
                                DSIcon.chevronRight.image
                                    .foregroundColor(DSColor.textMuted)
                                    .font(.system(size: 14, weight: .bold))
                            }
                            .padding(DSSpacing.lg)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(selectedSubCategory == subCategory ? DSColor.primary.opacity(0.1) : Color.white.opacity(0.05))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(selectedSubCategory == subCategory ? DSColor.primary : DSColor.border.opacity(0.2), lineWidth: 1.5)
                            )
                        }
                        .buttonStyle(CardButtonStyle())
                    }
                }
                .padding(.vertical, DSSpacing.xs)
            }
            
            Spacer()
        }
        .padding(DSSpacing.lg)
    }
}
