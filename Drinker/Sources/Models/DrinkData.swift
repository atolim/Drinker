import Foundation
import SwiftUI
import DesignSystem

public enum MainCategory: String, CaseIterable, Identifiable, Codable {
    case soju = "소주"
    case beer = "맥주"
    case wine = "와인"
    case whiskey = "위스키"
    
    public var id: String { self.rawValue }
    
    public var emoji: String {
        switch self {
        case .soju: return "🍶"
        case .beer: return "🍺"
        case .wine: return "🍷"
        case .whiskey: return "🥃"
        }
    }
}

public enum SubCategory: String, CaseIterable, Identifiable, Codable {
    // Soju
    case sojuClean = "깔끔/제로 슈거"
    case sojuOriginal = "오리지널/고도수"
    case sojuPremium = "프리미엄 증류식"
    case sojuFruit = "달달한 과일향"
    
    // Beer
    case beerLager = "청량한 라거"
    case beerAle = "풍미 가득 에일"
    case beerStout = "묵직한 흑맥주"
    case beerNonAlcohol = "논알코올"
    
    // Wine
    case wineRed = "레드 와인"
    case wineWhite = "화이트 와인"
    case wineSparkling = "스파클링/샴페인"
    case winePortNatural = "포트/내추럴 와인"
    
    // Whiskey
    case whiskeyHighball = "시원한 하이볼용"
    case whiskeyBlended = "대중적 블렌디드"
    case whiskeySingleMalt = "깊은 향 싱글몰트"
    case whiskeyBourbon = "타격감 버번"
    
    public var id: String { self.rawValue }
    
    public static func options(for mainCategory: MainCategory) -> [SubCategory] {
        switch mainCategory {
        case .soju:
            return [.sojuClean, .sojuOriginal, .sojuPremium, .sojuFruit]
        case .beer:
            return [.beerLager, .beerAle, .beerStout, .beerNonAlcohol]
        case .wine:
            return [.wineRed, .wineWhite, .wineSparkling, .winePortNatural]
        case .whiskey:
            return [.whiskeyHighball, .whiskeyBlended, .whiskeySingleMalt, .whiskeyBourbon]
        }
    }
}

public enum Situation: String, CaseIterable, Identifiable, Codable {
    case food = "기름진 야식과 반주"
    case solo = "조용하게 혼술"
    case party = "친구들과 홈파티"
    
    public var id: String { self.rawValue }
    
    public var emoji: String {
        switch self {
        case .food: return "🍗"
        case .solo: return "🕯️"
        case .party: return "🎉"
        }
    }
}

public struct DrinkProduct {
    public let brand: String
    public let comment: String
    public let emoji: String
}

// Struct to represent a recommendation mapped in the JSON
public struct DrinkRecommendation: Codable {
    public let main: MainCategory
    public let sub: SubCategory
    public let situation: Situation
    public let brand: String
    public let comment: String
    public let emoji: String
}

// Manager to load and query drink recommendations from the JSON resource file
public final class DrinkDataManager {
    public static let shared = DrinkDataManager()
    
    public private(set) var recommendations: [DrinkRecommendation] = []
    
    private init() {
        loadRecommendations()
    }
    
    private func loadRecommendations() {
        let bundle = Bundle(for: DrinkDataManager.self)
        guard let url = Bundle.main.url(forResource: "DrinksData", withExtension: "json") ?? bundle.url(forResource: "DrinksData", withExtension: "json") else {
            print("Warning: DrinksData.json not found in main bundle or class bundle.")
            return
        }
        
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            self.recommendations = try decoder.decode([DrinkRecommendation].self, from: data)
        } catch {
            print("Error loading or decoding DrinksData.json: \(error)")
        }
    }
    
    public func getRecommendation(main: MainCategory, sub: SubCategory, situation: Situation) -> DrinkProduct {
        if let match = recommendations.first(where: { $0.main == main && $0.sub == sub && $0.situation == situation }) {
            return DrinkProduct(brand: match.brand, comment: match.comment, emoji: match.emoji)
        }
        // Fallback
        return DrinkProduct(brand: "참이슬 후레쉬", comment: "오늘 저녁을 완벽하게 해줄 깔끔한 국민 소주 참이슬 후레쉬 한 잔!", emoji: "🍶")
    }
}

public extension DrinkProduct {
    static func getRecommendation(main: MainCategory, sub: SubCategory, situation: Situation) -> DrinkProduct {
        return DrinkDataManager.shared.getRecommendation(main: main, sub: sub, situation: situation)
    }
}

public extension MainCategory {
    var themeColor: Color {
        switch self {
        case .soju:
            return DSColor.primary
        case .beer:
            return Color(red: 245/255, green: 190/255, blue: 40/255) // Warm Golden Yellow
        case .wine:
            return Color(red: 184/255, green: 15/255, blue: 40/255) // Deep Crimson Red
        case .whiskey:
            return Color(red: 212/255, green: 110/255, blue: 36/255) // Luxurious Amber Bronze
        }
    }
    
    var themeColorName: String {
        switch self {
        case .soju:
            return "Primary Green"
        case .beer:
            return "Golden Yellow"
        case .wine:
            return "Crimson Red"
        case .whiskey:
            return "Amber Bronze"
        }
    }
    
    var themeColorHex: String {
        switch self {
        case .soju:
            return "#34D399"
        case .beer:
            return "#F5BE28"
        case .wine:
            return "#B80F28"
        case .whiskey:
            return "#D46E24"
        }
    }
}

