//
//  FlightSearchingRepositoryProtocol.swift
//  FlightSearch
//
//  Created by Gowtham Ravikumar on 22/12/25.
//


@MainActor
protocol FlightSearchingRepositoryProtocol {
    func fetchStations() async throws -> Stations
    func searchFlight(details: FlightSearchRequest) async throws -> FlightSearchResponse
}