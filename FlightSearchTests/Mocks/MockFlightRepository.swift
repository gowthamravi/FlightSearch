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

        switch searchFlightsResult {
        case .success(let flights):
            return flights
        case .failure(let error):
            throw error
        }
    }
}
