//
//  MockStationRepository.swift
//  FlightSearchTests
//

import Foundation
@testable import FlightSearch

final class MockStationRepository: StationRepositoryProtocol {
    var loadStationsResult: Result<[String: Station], Error> = .success([:])
    var loadStationsCalled = false
    var stations: [String: Station] = [:]

    func loadStations() async throws -> [String: Station] {
        loadStationsCalled = true
        let result = try loadStationsResult.get()
        stations = result
        return result
    }

    func getStation(by code: String) -> Station? {
        return stations[code]
    }

    func searchStations(query: String) -> [Station] {
        let lowercasedQuery = query.lowercased()
        return stations.values.filter { station in
            station.name.lowercased().contains(lowercasedQuery) ||
            station.code.lowercased().contains(lowercasedQuery) ||
            station.city.lowercased().contains(lowercasedQuery)
        }
    }

    func reset() {
        loadStationsResult = .success([:])
        loadStationsCalled = false
        stations = [:]
    }
}
