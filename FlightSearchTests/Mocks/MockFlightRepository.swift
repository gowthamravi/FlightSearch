//
//  MockFlightRepository.swift
//  FlightSearchTests
//

import Foundation
@testable import FlightSearch

@MainActor
final class MockFlightRepository: FlightRepositoryProtocol {
    var searchFlightsCalled = false
    var lastSearchOrigin: Station?
    var lastSearchDestination: Station?
    var lastSearchDate: Date?
    var lastSearchPassengers: PassengerCount?
    var mockFlights: [Flights] = []
    var shouldThrowError = false
    var errorToThrow: Error?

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

        if shouldThrowError {
            throw errorToThrow ?? NSError(domain: "MockError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Mock error"])
        }

        return mockFlights
    }
}
