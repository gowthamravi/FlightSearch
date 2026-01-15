//
//  MockStationRepository.swift
//  FlightSearchTests
//

import Foundation
@testable import FlightSearch

@MainActor
final class MockStationRepository: StationRepositoryProtocol {
    var stations: [String: Station] = [:]
    var loadStationsCalled = false
    var searchStationsCalled = false
    var lastSearchQuery: String?
    var shouldThrowError = false

    func loadStations() async throws -> [String: Station] {
        loadStationsCalled = true
        if shouldThrowError {
            throw StationRepositoryError.fileNotFound
        }
        return stations
    }

    func getStation(by code: String) -> Station? {
        return stations[code]
    }

    func searchStations(query: String) -> [Station] {
        searchStationsCalled = true
        lastSearchQuery = query

        guard !query.isEmpty else {
            return Array(stations.values).sorted { $0.code < $1.code }
        }

        let lowercasedQuery = query.lowercased()
        return stations.values.filter {
            $0.name.lowercased().contains(lowercasedQuery) ||
            $0.code.lowercased().contains(lowercasedQuery)
        }.sorted { $0.code < $1.code }
    }

    func setMockStations(_ stationList: [Station]) {
        for station in stationList {
            stations[station.code] = station
        }
    }
}
