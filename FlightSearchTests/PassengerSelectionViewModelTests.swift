//
//  PassengerSelectionViewModelTests.swift
//  FlightSearchTests
//

import Testing
import Foundation
@testable import FlightSearch

@Suite("PassengerSelectionViewModel Tests")
@MainActor
struct PassengerSelectionViewModelTests {

    @Test("Initial state has one adult")
    func testInitialState() async {
        let viewModel = PassengerSelectionViewModel()

        #expect(viewModel.adults == 1)
        #expect(viewModel.teens == 0)
        #expect(viewModel.children == 0)
        #expect(viewModel.infants == 0)
        #expect(viewModel.totalPassengers == 1)
    }

    @Test("Increment adults increases count")
    func testIncrementAdults() async {
        let viewModel = PassengerSelectionViewModel()

        viewModel.incrementAdults()

        #expect(viewModel.adults == 2)
        #expect(viewModel.totalPassengers == 2)
    }

    @Test("Decrement adults decreases count but not below 1")
    func testDecrementAdults() async {
        let viewModel = PassengerSelectionViewModel()
        viewModel.incrementAdults()
        viewModel.incrementAdults()

        viewModel.decrementAdults()

        #expect(viewModel.adults == 2)

        viewModel.decrementAdults()

        #expect(viewModel.adults == 1)

        viewModel.decrementAdults()

        #expect(viewModel.adults == 1)
    }

    @Test("Increment and decrement teens")
    func testTeensCount() async {
        let viewModel = PassengerSelectionViewModel()

        viewModel.incrementTeens()
        viewModel.incrementTeens()

        #expect(viewModel.teens == 2)

        viewModel.decrementTeens()

        #expect(viewModel.teens == 1)

        viewModel.decrementTeens()

        #expect(viewModel.teens == 0)

        viewModel.decrementTeens()

        #expect(viewModel.teens == 0)
    }

    @Test("Increment and decrement children")
    func testChildrenCount() async {
        let viewModel = PassengerSelectionViewModel()

        viewModel.incrementChildren()
        viewModel.incrementChildren()
        viewModel.incrementChildren()

        #expect(viewModel.children == 3)

        viewModel.decrementChildren()

        #expect(viewModel.children == 2)
    }

    @Test("Increment and decrement infants")
    func testInfantsCount() async {
        let viewModel = PassengerSelectionViewModel()

        viewModel.incrementInfants()

        #expect(viewModel.infants == 1)

        viewModel.decrementInfants()

        #expect(viewModel.infants == 0)

        viewModel.decrementInfants()

        #expect(viewModel.infants == 0)
    }

    @Test("Total passengers calculates correctly")
    func testTotalPassengers() async {
        let viewModel = PassengerSelectionViewModel()

        viewModel.incrementAdults()
        viewModel.incrementTeens()
        viewModel.incrementTeens()
        viewModel.incrementChildren()
        viewModel.incrementInfants()

        #expect(viewModel.totalPassengers == 6)
    }

    @Test("Passenger summary formats correctly for single adult")
    func testPassengerSummarySingleAdult() async {
        let viewModel = PassengerSelectionViewModel()

        #expect(viewModel.passengerSummary == "1 Adult")
    }

    @Test("Passenger summary formats correctly for multiple passengers")
    func testPassengerSummaryMultiple() async {
        let viewModel = PassengerSelectionViewModel()
        viewModel.incrementAdults()
        viewModel.incrementTeens()
        viewModel.incrementChildren()
        viewModel.incrementChildren()

        #expect(viewModel.passengerSummary.contains("2 Adults"))
        #expect(viewModel.passengerSummary.contains("1 Teen"))
        #expect(viewModel.passengerSummary.contains("2 Children"))
    }

    @Test("Compact summary shows correct format")
    func testCompactSummary() async {
        let viewModel = PassengerSelectionViewModel()

        #expect(viewModel.compactSummary == "1 Adult")

        viewModel.incrementAdults()

        #expect(viewModel.compactSummary == "2 Passengers")
    }

    @Test("Get passenger count returns correct struct")
    func testGetPassengerCount() async {
        let viewModel = PassengerSelectionViewModel()
        viewModel.incrementAdults()
        viewModel.incrementTeens()
        viewModel.incrementChildren()
        viewModel.incrementInfants()

        let count = viewModel.getPassengerCount()

        #expect(count.adults == 2)
        #expect(count.teens == 1)
        #expect(count.children == 1)
        #expect(count.infants == 1)
        #expect(count.total == 5)
    }

    @Test("Set passenger count updates all values")
    func testSetPassengerCount() async {
        let viewModel = PassengerSelectionViewModel()
        let count = PassengerCount(adults: 3, teens: 2, children: 1, infants: 0)

        viewModel.setPassengerCount(count)

        #expect(viewModel.adults == 3)
        #expect(viewModel.teens == 2)
        #expect(viewModel.children == 1)
        #expect(viewModel.infants == 0)
    }
}
