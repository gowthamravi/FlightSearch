//
//  FlightSearchViewModelTests.swift
//  FlightSearchTests
//

import Foundation
import Testing
@testable import FlightSearch

@Suite("FlightSearchViewModel Tests")
@MainActor
struct FlightSearchViewModelTests {

    // MARK: - Initial State Tests

    @Test("Initial state has nil origin")
    func initialOriginIsNil() {
        let viewModel = createViewModel()
        #expect(viewModel.origin == nil)
    }

    @Test("Initial state has nil destination")
    func initialDestinationIsNil() {
        let viewModel = createViewModel()
        #expect(viewModel.destination == nil)
    }

    @Test("Initial state has default passengers")
    func initialPassengersHasDefaultValues() {
        let viewModel = createViewModel()
        #expect(viewModel.passengers.adults == 1)
        #expect(viewModel.passengers.teens == 0)
        #expect(viewModel.passengers.children == 0)
        #expect(viewModel.passengers.infants == 0)
    }

    @Test("Initial state has empty flights array")
    func initialFlightsIsEmpty() {
        let viewModel = createViewModel()
        #expect(viewModel.flights.isEmpty)
    }

    @Test("Initial state is not loading")
    func initialIsLoadingIsFalse() {
        let viewModel = createViewModel()
        #expect(viewModel.isLoading == false)
    }

    @Test("Initial state has no error message")
    func initialErrorMessageIsNil() {
        let viewModel = createViewModel()
        #expect(viewModel.errorMessage == nil)
    }

    @Test("Initial trip type is one way")
    func initialTripTypeIsOneWay() {
        let viewModel = createViewModel()
        #expect(viewModel.selectedTripType == .oneWay)
    }

    // MARK: - Swap Stations Tests

    @Test("Swap stations exchanges origin and destination")
    func swapStationsExchangesValues() {
        let viewModel = createViewModel()
        viewModel.origin = TestData.mumbaiStation
        viewModel.destination = TestData.sydneyStation

        viewModel.swapStations()

        #expect(viewModel.origin?.code == "SYD")
        #expect(viewModel.destination?.code == "BOM")
    }

    @Test("Swap stations with nil origin")
    func swapStationsWithNilOrigin() {
        let viewModel = createViewModel()
        viewModel.origin = nil
        viewModel.destination = TestData.sydneyStation

        viewModel.swapStations()

        #expect(viewModel.origin?.code == "SYD")
        #expect(viewModel.destination == nil)
    }

    @Test("Swap stations with nil destination")
    func swapStationsWithNilDestination() {
        let viewModel = createViewModel()
        viewModel.origin = TestData.mumbaiStation
        viewModel.destination = nil

        viewModel.swapStations()

        #expect(viewModel.origin == nil)
        #expect(viewModel.destination?.code == "BOM")
    }

    @Test("Swap stations with both nil")
    func swapStationsWithBothNil() {
        let viewModel = createViewModel()
        viewModel.origin = nil
        viewModel.destination = nil

        viewModel.swapStations()

        #expect(viewModel.origin == nil)
        #expect(viewModel.destination == nil)
    }

    // MARK: - Update Passengers Tests

    @Test("Update passengers sets correct values")
    func updatePassengersSetsValues() {
        let viewModel = createViewModel()

        viewModel.updatePassengers(adults: 2, teens: 1, children: 2, infants: 1)

        #expect(viewModel.passengers.adults == 2)
        #expect(viewModel.passengers.teens == 1)
        #expect(viewModel.passengers.children == 2)
        #expect(viewModel.passengers.infants == 1)
    }

    @Test("Update passengers calculates correct total")
    func updatePassengersCalculatesTotal() {
        let viewModel = createViewModel()

        viewModel.updatePassengers(adults: 2, teens: 1, children: 2, infants: 1)

        #expect(viewModel.passengers.total == 6)
    }

    // MARK: - Search Flights Tests

    @Test("Search flights without origin shows error")
    func searchFlightsWithoutOriginShowsError() async {
        let viewModel = createViewModel()
        viewModel.destination = TestData.sydneyStation

        await viewModel.searchFlights()

        #expect(viewModel.errorMessage == "Please select both origin and destination")
    }

    @Test("Search flights without destination shows error")
    func searchFlightsWithoutDestinationShowsError() async {
        let viewModel = createViewModel()
        viewModel.origin = TestData.mumbaiStation

        await viewModel.searchFlights()

        #expect(viewModel.errorMessage == "Please select both origin and destination")
    }

    @Test("Search flights calls repository with correct parameters")
    func searchFlightsCallsRepository() async {
        let mockFlightRepo = MockFlightRepository()
        let viewModel = createViewModel(flightRepository: mockFlightRepo)
        viewModel.origin = TestData.mumbaiStation
        viewModel.destination = TestData.sydneyStation

        await viewModel.searchFlights()

        #expect(mockFlightRepo.searchFlightsCalled == true)
        #expect(mockFlightRepo.lastSearchOrigin?.code == "BOM")
        #expect(mockFlightRepo.lastSearchDestination?.code == "SYD")
    }

    @Test("Search flights sets loading state during search")
    func searchFlightsSetsLoadingState() async {
        let viewModel = createViewModel()
        viewModel.origin = TestData.mumbaiStation
        viewModel.destination = TestData.sydneyStation

        await viewModel.searchFlights()

        #expect(viewModel.isLoading == false)
    }

    @Test("Search flights clears error message on new search")
    func searchFlightsClearsErrorMessage() async {
        let viewModel = createViewModel()
        viewModel.origin = TestData.mumbaiStation
        viewModel.destination = TestData.sydneyStation
        viewModel.errorMessage = "Previous error"

        await viewModel.searchFlights()

        #expect(viewModel.errorMessage == nil)
    }

    // MARK: - Load Stations Tests

    @Test("Load stations calls repository")
    func loadStationsCallsRepository() async {
        let mockStationRepo = MockStationRepository()
        mockStationRepo.loadStationsResult = .success(TestData.testStations)
        let viewModel = createViewModel(stationRepository: mockStationRepo)

        await viewModel.loadStations()

        #expect(mockStationRepo.loadStationsCalled == true)
    }

    @Test("Load stations failure sets error message")
    func loadStationsFailureSetsErrorMessage() async {
        let mockStationRepo = MockStationRepository()
        mockStationRepo.loadStationsResult = .failure(NSError(domain: "test", code: 1, userInfo: [NSLocalizedDescriptionKey: "Network error"]))
        let viewModel = createViewModel(stationRepository: mockStationRepo)

        await viewModel.loadStations()

        #expect(viewModel.errorMessage?.contains("Failed to load stations") == true)
    }

    // MARK: - Trip Type Tests

    @Test("Can change trip type to round trip")
    func canChangeTripTypeToRoundTrip() {
        let viewModel = createViewModel()

        viewModel.selectedTripType = .roundTrip

        #expect(viewModel.selectedTripType == .roundTrip)
    }

    @Test("Can change trip type back to one way")
    func canChangeTripTypeToOneWay() {
        let viewModel = createViewModel()
        viewModel.selectedTripType = .roundTrip

        viewModel.selectedTripType = .oneWay

        #expect(viewModel.selectedTripType == .oneWay)
    }

    // MARK: - Helper Methods

    private func createViewModel(
        flightRepository: FlightRepositoryProtocol? = nil,
        stationRepository: StationRepositoryProtocol? = nil
    ) -> FlightSearchViewModel {
        return FlightSearchViewModel(
            flightRepository: flightRepository ?? MockFlightRepository(),
            stationRepository: stationRepository ?? MockStationRepository()
        )
    }
}
