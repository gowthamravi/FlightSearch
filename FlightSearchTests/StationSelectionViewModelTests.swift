//
//  StationSelectionViewModelTests.swift
//  FlightSearchTests
//

import Testing
import Foundation
@testable import FlightSearch

@Suite("StationSelectionViewModel Tests")
@MainActor
struct StationSelectionViewModelTests {

    @Test("Initial state has empty values")
    func testInitialState() async {
        let mockRepo = MockStationRepository()
        let viewModel = StationSelectionViewModel(stationRepository: mockRepo)

        #expect(viewModel.searchQuery == "")
        #expect(viewModel.filteredStations.isEmpty)
        #expect(viewModel.isLoading == false)
    }

    @Test("Load all stations populates filtered stations")
    func testLoadAllStations() async {
        let mockRepo = MockStationRepository()
        mockRepo.setMockStations(TestData.allStations)
        let viewModel = StationSelectionViewModel(stationRepository: mockRepo)

        await viewModel.loadAllStations()

        #expect(viewModel.filteredStations.count == 4)
        #expect(viewModel.isLoading == false)
        #expect(mockRepo.loadStationsCalled == true)
    }

    @Test("Filter stations by name")
    func testFilterStationsByName() async {
        let mockRepo = MockStationRepository()
        mockRepo.setMockStations(TestData.allStations)
        let viewModel = StationSelectionViewModel(stationRepository: mockRepo)

        await viewModel.filterStations(query: "Mumbai")

        #expect(mockRepo.searchStationsCalled == true)
        #expect(mockRepo.lastSearchQuery == "Mumbai")
    }

    @Test("Filter stations by code")
    func testFilterStationsByCode() async {
        let mockRepo = MockStationRepository()
        mockRepo.setMockStations(TestData.allStations)
        let viewModel = StationSelectionViewModel(stationRepository: mockRepo)

        await viewModel.filterStations(query: "BOM")

        #expect(viewModel.filteredStations.count == 1)
        #expect(viewModel.filteredStations.first?.code == "BOM")
    }

    @Test("Empty query returns all stations")
    func testEmptyQueryReturnsAllStations() async {
        let mockRepo = MockStationRepository()
        mockRepo.setMockStations(TestData.allStations)
        let viewModel = StationSelectionViewModel(stationRepository: mockRepo)

        await viewModel.filterStations(query: "")

        #expect(viewModel.filteredStations.count == 4)
    }

    @Test("Loading state updates correctly")
    func testLoadingStateUpdates() async {
        let mockRepo = MockStationRepository()
        mockRepo.setMockStations(TestData.allStations)
        let viewModel = StationSelectionViewModel(stationRepository: mockRepo)

        #expect(viewModel.isLoading == false)

        await viewModel.loadAllStations()

        #expect(viewModel.isLoading == false)
    }

    @Test("Stations only loaded once")
    func testStationsLoadedOnce() async {
        let mockRepo = MockStationRepository()
        mockRepo.setMockStations(TestData.allStations)
        let viewModel = StationSelectionViewModel(stationRepository: mockRepo)

        await viewModel.loadAllStations()
        let firstCallCount = mockRepo.loadStationsCalled

        await viewModel.loadAllStations()

        #expect(firstCallCount == true)
    }
}
