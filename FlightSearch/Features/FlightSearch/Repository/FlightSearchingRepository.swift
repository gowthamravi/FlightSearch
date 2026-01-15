//
//  FlightSearchService.swift
//  FlightSearch
//
//  Created by Gowtham on 02/11/2023.
//

import Foundation
import ServiceHandler

@MainActor
class FlightSearchingRepository: FlightSearchingRepositoryProtocol {
    private nonisolated(unsafe) let service: NetworkServiable

    init(service: NetworkServiable) {
        self.service = service
    }

    func fetchStations() async throws -> Stations {
        try await service.fetch(request: Requests.AirportStation.lists())
    }

    func searchFlight(details: FlightSearchRequest) async throws -> FlightSearchResponse {
        try await service.fetch(request: Requests.FlightSearchAPI.searchFlight(details: details))
    }
}
