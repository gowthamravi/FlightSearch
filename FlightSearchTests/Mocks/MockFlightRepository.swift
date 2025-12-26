//
//  MockFlightRepository.swift
//  FlightSearchTests
//

import Foundation
@testable import FlightSearch

final class MockFlightRepository: FlightRepositoryProtocol {
    var searchFlightsResult: Result<[Flights], Error> = .success([])
    var searchFlightsCalled = false
    var lastSearchOrigin: Station?
    var lastSearchDestination: Station?
    var lastSearchDate: Date?
    var lastSearchPassengers: PassengerCount?

    func searchFlights(
        origin: Station,
        destination: Station,
        departureDate: Date,
        passengers: PassengerCount
    ) async throws -> [Flights] {
        searchFlightsCalled = true
        lastSearchOrigin = origin
        lastSearchDestination = destination
        lastSearchDate = departureDate
        lastSearchPassengers = passengers
        return try searchFlightsResult.get()
    }

    func reset() {
        searchFlightsResult = .success([])
        searchFlightsCalled = false
        lastSearchOrigin = nil
        lastSearchDestination = nil
        lastSearchDate = nil
        lastSearchPassengers = nil
    }
}
