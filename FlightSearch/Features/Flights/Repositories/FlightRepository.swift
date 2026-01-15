//
//  FlightRepository.swift
//  FlightSearch
//
//  Created by Claude Code on 22/12/2025.
//

import Foundation

@MainActor
final class FlightRepository: FlightRepositoryProtocol {
    private let service: FlightSearchingRepository

    init(service: FlightSearchingRepository) {
        self.service = service
    }

    func searchFlights(
        origin: Station,
        destination: Station,
        departureDate: Date,
        passengers: PassengerCount
    ) async throws -> [Flights] {
        let searchRequest = FlightSearchRequest(
            origin: origin,
            destination: destination,
            departureDate: departureDate,
            passengers: passengers
        )

        let response = try await service.searchFlight(details: searchRequest)
        return response.data?.flights ?? []
    }
}

struct FlightSearchRequest {
    let origin: Station
    let destination: Station
    let departureDate: Date
    let passengers: PassengerCount
}
