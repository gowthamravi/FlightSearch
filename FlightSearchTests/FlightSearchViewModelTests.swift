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

    let mockFlightRepository = MockFlightRepository()
    let mockStationRepository = MockStationRepository()

    func createViewModel() -> FlightSearchViewModel {
        return FlightSearchViewModel(
            flightRepository: mockFlightRepository,
            stationRepository: mockStationRepository
        )
    }

    // MARK: - Initial State Tests

    @Test("Origin is nil on initialization")
    func originIsNil() {
        let viewModel = createViewModel()
        #expect(viewModel.origin == nil)
    }

    @Test("Destination is nil on initialization")
    func destinationIsNil() {
        let viewModel = createViewModel()
        #expect(viewModel.destination == nil)
    }

    @Test("Departure date defaults to today")
    func departureDateIsToday() {
        let viewModel = createViewModel()
        let calendar = Calendar.current
        #expect(calendar.isDateInToday(viewModel.departureDate))
    }

    @Test("Passengers default to one adult")
    func passengersDefaultToOneAdult() {
        let viewModel = createViewModel()
        #expect(viewModel.passengers.adults == 1)
        #expect(viewModel.passengers.teens == 0)
        #expect(viewModel.passengers.children == 0)
        #expect(viewModel.passengers.infants == 0)
    }

    @Test("Flights array is empty on initialization")
    func flightsArrayIsEmpty() {
        let viewModel = createViewModel()
        #expect(viewModel.flights.isEmpty)
    }

    @Test("isLoading is false on initialization")
    func isLoadingIsFalse() {
        let viewModel = createViewModel()
        #expect(viewModel.isLoading == false)
    }

    @Test("Error message is nil on initialization")
    func errorMessageIsNil() {
        let viewModel = createViewModel()
        #expect(viewModel.errorMessage == nil)
    }

    @Test("Trip type defaults to oneWay")
    func tripTypeIsOneWay() {
        let viewModel = createViewModel()
        #expect(viewModel.selectedTripType == .oneWay)
    }

    // MARK: - loadStations Tests

    @Test("Load stations success - no error message")
    func loadStationsSuccess() async {
        mockStationRepository.loadStationsResult = .success(TestData.sampleStations)
        let viewModel = createViewModel()

        await viewModel.loadStations()

        #expect(viewModel.errorMessage == nil)
        #expect(mockStationRepository.loadStationsCalled == true)
    }

    @Test("Load stations failure - sets error message")
    func loadStationsFailure() async {
        mockStationRepository.loadStationsResult = .failure(TestError.networkError)
        let viewModel = createViewModel()

        await viewModel.loadStations()

        #expect(viewModel.errorMessage != nil)
        #expect(viewModel.errorMessage?.contains("Failed to load stations") == true)
    }

    // MARK: - swapStations Tests

    @Test("Swap stations when both are set")
    func swapStationsBothSet() {
        let viewModel = createViewModel()
        viewModel.origin = TestData.mumbaiStation
        viewModel.destination = TestData.sydneyStation

        viewModel.swapStations()

        #expect(viewModel.origin?.code == "SYD")
        #expect(viewModel.destination?.code == "BOM")
    }

    @Test("Swap stations when only origin is set")
    func swapStationsOriginOnly() {
        let viewModel = createViewModel()
        viewModel.origin = TestData.mumbaiStation
        viewModel.destination = nil

        viewModel.swapStations()

        #expect(viewModel.origin == nil)
        #expect(viewModel.destination?.code == "BOM")
    }

    @Test("Swap stations when only destination is set")
    func swapStationsDestinationOnly() {
        let viewModel = createViewModel()
        viewModel.origin = nil
        viewModel.destination = TestData.sydneyStation

        viewModel.swapStations()

        #expect(viewModel.origin?.code == "SYD")
        #expect(viewModel.destination == nil)
    }

    @Test("Swap stations when both are nil")
    func swapStationsBothNil() {
        let viewModel = createViewModel()
        viewModel.origin = nil
        viewModel.destination = nil

        viewModel.swapStations()

        #expect(viewModel.origin == nil)
        #expect(viewModel.destination == nil)
    }

    // MARK: - searchFlights Tests

    @Test("Search flights with missing origin shows error")
    func searchFlightsMissingOrigin() async {
        let viewModel = createViewModel()
        viewModel.origin = nil
        viewModel.destination = TestData.sydneyStation

        await viewModel.searchFlights()

        #expect(viewModel.errorMessage == "Please select both origin and destination")
        #expect(mockFlightRepository.searchFlightsCalled == false)
    }

    @Test("Search flights with missing destination shows error")
    func searchFlightsMissingDestination() async {
        let viewModel = createViewModel()
        viewModel.origin = TestData.mumbaiStation
        viewModel.destination = nil

        await viewModel.searchFlights()

        #expect(viewModel.errorMessage == "Please select both origin and destination")
        #expect(mockFlightRepository.searchFlightsCalled == false)
    }

    @Test("Search flights success populates flights array")
    func searchFlightsSuccess() async {
        mockFlightRepository.searchFlightsResult = .success(TestData.sampleFlights)
        let viewModel = createViewModel()
        viewModel.origin = TestData.mumbaiStation
        viewModel.destination = TestData.sydneyStation

        await viewModel.searchFlights()

        #expect(viewModel.flights.count == 1)
        #expect(viewModel.isLoading == false)
        #expect(viewModel.errorMessage == nil)
    }

    @Test("Search flights success clears previous error")
    func searchFlightsSuccessClearsError() async {
        mockFlightRepository.searchFlightsResult = .success(TestData.sampleFlights)
        let viewModel = createViewModel()
        viewModel.origin = TestData.mumbaiStation
        viewModel.destination = TestData.sydneyStation
        viewModel.errorMessage = "Previous error"

        await viewModel.searchFlights()

        #expect(viewModel.errorMessage == nil)
    }

    @Test("Search flights failure sets error message")
    func searchFlightsFailure() async {
        mockFlightRepository.searchFlightsResult = .failure(TestError.serverError)
        let viewModel = createViewModel()
        viewModel.origin = TestData.mumbaiStation
        viewModel.destination = TestData.sydneyStation

        await viewModel.searchFlights()

        #expect(viewModel.errorMessage != nil)
        #expect(viewModel.isLoading == false)
        #expect(viewModel.flights.isEmpty)
    }

    @Test("Search flights sets loading state correctly")
    func searchFlightsLoadingState() async {
        mockFlightRepository.searchFlightsResult = .success([])
        let viewModel = createViewModel()
        viewModel.origin = TestData.mumbaiStation
        viewModel.destination = TestData.sydneyStation

        await viewModel.searchFlights()

        #expect(viewModel.isLoading == false)
    }

    @Test("Search flights passes correct parameters to repository")
    func searchFlightsPassesCorrectParams() async {
        mockFlightRepository.searchFlightsResult = .success([])
        let viewModel = createViewModel()
        viewModel.origin = TestData.mumbaiStation
        viewModel.destination = TestData.sydneyStation
        let testDate = Date()
        viewModel.departureDate = testDate

        await viewModel.searchFlights()

        #expect(mockFlightRepository.searchFlightsCalled == true)
        #expect(mockFlightRepository.lastSearchOrigin?.code == "BOM")
        #expect(mockFlightRepository.lastSearchDestination?.code == "SYD")
        #expect(mockFlightRepository.lastSearchPassengers?.adults == 1)
    }

    // MARK: - updatePassengers Tests

    @Test("Update passengers updates adults correctly")
    func updatePassengersAdults() {
        let viewModel = createViewModel()

        viewModel.updatePassengers(adults: 3, teens: 0, children: 0, infants: 0)

        #expect(viewModel.passengers.adults == 3)
    }

    @Test("Update passengers updates all values correctly")
    func updatePassengersAllValues() {
        let viewModel = createViewModel()

        viewModel.updatePassengers(adults: 2, teens: 1, children: 2, infants: 1)

        #expect(viewModel.passengers.adults == 2)
        #expect(viewModel.passengers.teens == 1)
        #expect(viewModel.passengers.children == 2)
        #expect(viewModel.passengers.infants == 1)
    }

    @Test("Update passengers calculates total correctly")
    func updatePassengersTotalCalculation() {
        let viewModel = createViewModel()

        viewModel.updatePassengers(adults: 2, teens: 1, children: 2, infants: 1)

        #expect(viewModel.passengers.total == 6)
    }

    // MARK: - TripType Tests

    @Test("Trip type can be set to roundTrip")
    func tripTypeRoundTrip() {
        let viewModel = createViewModel()

        viewModel.selectedTripType = .roundTrip

        #expect(viewModel.selectedTripType == .roundTrip)
    }

    @Test("Trip type can be set to oneWay")
    func tripTypeOneWay() {
        let viewModel = createViewModel()
        viewModel.selectedTripType = .roundTrip

        viewModel.selectedTripType = .oneWay

        #expect(viewModel.selectedTripType == .oneWay)
    }
}
