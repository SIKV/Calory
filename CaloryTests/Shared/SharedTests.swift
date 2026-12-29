import Foundation
import Testing

@testable import Calory

@MainActor
struct SharedTests {

    @Test func hourLabelShowsTheHour() {
        #expect(label(for: 4).contains(4.formatted()))
    }

    @Test func everyHourHasItsOwnLabel() {
        #expect(Set((0...23).map(label(for:))).count == 24)
    }

    @Test func privacyPolicyURLIsValid() {
        #expect(URL(string: privacyPolicyURL)?.scheme == "https")
    }
}
