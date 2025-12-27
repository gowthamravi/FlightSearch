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
        switch loadStationsResult {
        case .success(let stations):
            self.stations = stations
            return stations
        case .failure(let error):
            throw error
        }
    }

    func getStation(by code: String) -> Station? {
        return stations[code]
    }

    func searchStations(query: String) -> [Station] {
        return stations.values.filter { station in
            station.name.lowercased().contains(query.lowercased()) ||
            station.code.lowercased().contains(query.lowercased()) ||
            station.city.lowercased().contains(query.lowercased())
        }
    }
}
