import XCTest
@testable import Drinker

final class DrinkerTests: XCTestCase {
    func testRecommendation() {
        let recommendation = DrinkProduct.getRecommendation(main: .whiskey, sub: .whiskeyHighball, situation: .food)
        XCTAssertEqual(recommendation.brand, "산토리 가쿠빈")
    }
}
