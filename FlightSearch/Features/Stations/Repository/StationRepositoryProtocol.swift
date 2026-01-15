//
//  StationRepositoryProtocol.swift
//  FlightSearch
//
//  Created by Claude Code on 22/12/2025.
//

import Foundation

@MainActor
protocol StationRepositoryProtocol {
    func loadStations() async throws -> [String: Station]
    func getStation(by code: String) -> Station?
    func searchStations(query: String) -> [Station]
}
