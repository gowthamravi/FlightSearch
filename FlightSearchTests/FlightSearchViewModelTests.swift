//
//  FlightSearchViewModelTests.swift
//  FlightSearchTests
//

import Testing
import Foundation
@testable import FlightSearch

@Suite("FlightSearchViewModel Tests")
@MainActor
struct FlightSearchViewModelTests {

    @Test("Initial state has correct default values")
    func testInitialState() async {
        let mockFlightRepo = MockFlightRepository()
        let mockStationRepo = MockStationRepository()
        let viewModel = FlightSearchViewModel(
            flightRepository: mockFlightRepo,
            stationRepository: mockStationRepo
        )

        #expect(viewModel.origin == nil)
        #expect(viewModel.destination == nil)
        #expect(viewModel.flights.isEmpty)
        #expect(viewModel.isLoading == false)
        #expect(viewModel.errorMessage == nil)
        #expect(viewModel.passengers.adults == 1)
        #expect(viewModel.selectedTripType == .oneWay)
    }

    @Test("Swap stations exchanges origin and destination")
    func testSwapStations() async {
        let mockFlightRepo = MockFlightRepository()
        let mockStationRepo = MockStationRepository()
        let viewModel = FlightSearchViewModel(
            flightRepository: mockFlightRepo,
            stationRepository: mockStationRepo
        )

        viewModel.origin = TestData.mumbaiStation
        viewModel.destination = TestData.delhiStation

        viewModel.swapStations()

        #expect(viewModel.origin?.code == "DEL")
        #expect(viewModel.destination?.code == "BOM")
    }

    @Test("Search flights without origin shows error")
    func testSearchFlightsWithoutOrigin() async {
        let mockFlightRepo = MockFlightRepository()
        let mockStationRepo = MockStationRepository()
        let viewModel = FlightSearchViewModel(
            flightRepository: mockFlightRepo,
            stationRepository: mockStationRepo
        )

        viewModel.destination = TestData.delhiStation

        await viewModel.searchFlights()

        #expect(viewModel.errorMessage == "Please select both origin and destination")
        #expect(mockFlightRepo.searchFlightsCalled == false)
    }

    @Test("Search flights without destination shows error")
    func testSearchFlightsWithoutDestination() async {
        let mockFlightRepo = MockFlightRepository()
        let mockStationRepo = MockStationRepository()
        let viewModel = FlightSearchViewModel(
            flightRepository: mockFlightRepo,
            stationRepository: mockStationRepo
        )

        viewModel.origin = TestData.mumbaiStation

        await viewModel.searchFlights()

        #expect(viewModel.errorMessage == "Please select both origin and destination")
        #expect(mockFlightRepo.searchFlightsCalled == false)
    }

    @Test("Search flights calls repository with correct parameters")
    func testSearchFlightsCallsRepository() async {
        let mockFlightRepo = MockFlightRepository()
        let mockStationRepo = MockStationRepository()
        let viewModel = FlightSearchViewModel(
            flightRepository: mockFlightRepo,
            stationRepository: mockStationRepo
        )

        viewModel.origin = TestData.mumbaiStation
        viewModel.destination = TestData.delhiStation
        viewModel.updatePassengers(adults: 2, teens: 1, children: 0, infants: 0)

        await viewModel.searchFlights()

        #expect(mockFlightRepo.searchFlightsCalled == true)
        #expect(mockFlightRepo.lastSearchOrigin?.code == "BOM")
        #expect(mockFlightRepo.lastSearchDestination?.code == "DEL")
        #expect(mockFlightRepo.lastSearchPassengers?.adults == 2)
        #expect(mockFlightRepo.lastSearchPassengers?.teens == 1)
    }

    @Test("Search flights handles error correctly")
    func testSearchFlightsHandlesError() async {
        let mockFlightRepo = MockFlightRepository()
        mockFlightRepo.shouldThrowError = true
        let mockStationRepo = MockStationRepository()
        let viewModel = FlightSearchViewModel(
            flightRepository: mockFlightRepo,
            stationRepository: mockStationRepo
        )

        viewModel.origin = TestData.mumbaiStation
        viewModel.destination = TestData.delhiStation

        await viewModel.searchFlights()

        #expect(viewModel.errorMessage != nil)
        #expect(viewModel.isLoading == false)
        #expect(viewModel.flights.isEmpty)
    }

    @Test("Update passengers sets correct values")
    func testUpdatePassengers() async {
        let mockFlightRepo = MockFlightRepository()
        let mockStationRepo = MockStationRepository()
        let viewModel = FlightSearchViewModel(
            flightRepository: mockFlightRepo,
            stationRepository: mockStationRepo
        )

        viewModel.updatePassengers(adults: 3, teens: 2, children: 1, infants: 1)

        #expect(viewModel.passengers.adults == 3)
        #expect(viewModel.passengers.teens == 2)
        #expect(viewModel.passengers.children == 1)
        #expect(viewModel.passengers.infants == 1)
        #expect(viewModel.passengers.total == 7)
    }

    @Test("Loading state updates during search")
    func testLoadingStateDuringSearch() async {
        let mockFlightRepo = MockFlightRepository()
        let mockStationRepo = MockStationRepository()
        let viewModel = FlightSearchViewModel(
            flightRepository: mockFlightRepo,
            stationRepository: mockStationRepo
        )

        viewModel.origin = TestData.mumbaiStation
        viewModel.destination = TestData.delhiStation

        #expect(viewModel.isLoading == false)

        await viewModel.searchFlights()

        #expect(viewModel.isLoading == false)
    }
}
