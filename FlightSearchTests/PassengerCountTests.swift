//
//  PassengerCountTests.swift
//  FlightSearchTests
//

import Testing
import Foundation
@testable import FlightSearch

@Suite("PassengerCount Tests")
struct PassengerCountTests {

    @Test("Default values are 1 adult and 0 others")
    func defaultValues() {
        let passengerCount = PassengerCount()

        #expect(passengerCount.adults == 1)
        #expect(passengerCount.teens == 0)
        #expect(passengerCount.children == 0)
        #expect(passengerCount.infants == 0)
    }

    @Test("Custom values are set correctly")
    func customValues() {
        let passengerCount = PassengerCount(
            adults: 2,
            teens: 1,
            children: 3,
            infants: 1
        )

        #expect(passengerCount.adults == 2)
        #expect(passengerCount.teens == 1)
        #expect(passengerCount.children == 3)
        #expect(passengerCount.infants == 1)
    }

    @Test("Total calculates sum of all passengers")
    func totalCalculation() {
        let passengerCount = PassengerCount(
            adults: 2,
            teens: 1,
            children: 2,
            infants: 1
        )

        #expect(passengerCount.total == 6)
    }

    @Test("Total is zero when all values are zero")
    func totalWithAllZeros() {
        let passengerCount = PassengerCount(
            adults: 0,
            teens: 0,
            children: 0,
            infants: 0
        )

        #expect(passengerCount.total == 0)
    }
}
