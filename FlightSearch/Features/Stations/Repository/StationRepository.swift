//
//  StationRepository.swift
//  FlightSearch
//
//  Created by Claude Code on 22/12/2025.
//

import Foundation

@MainActor
final class StationRepository: StationRepositoryProtocol {
    private var stations: [String: Station] = [:]

    func loadStations() async throws -> [String: Station] {
        guard let path = Bundle.main.path(forResource: "airport", ofType: "json") else {
            throw StationRepositoryError.fileNotFound
        }

        let fileUrl = URL(fileURLWithPath: path)
        let data = try Data(contentsOf: fileUrl)
        let stationsList = try JSONDecoder().decode([Station].self, from: data)

        var stationsDict: [String: Station] = [:]
        for station in stationsList {
            stationsDict[station.code] = station
        }

        self.stations = stationsDict
        return stationsDict
    }

    func getStation(by code: String) -> Station? {
        return stations[code]
    }

    func searchStations(query: String) -> [Station] {
        guard !query.isEmpty else {
            return Array(stations.values).sorted { $0.code < $1.code }
        }

        let lowercasedQuery = query.lowercased()
        return stations.values.filter {
            $0.name.lowercased().contains(lowercasedQuery) ||
            $0.code.lowercased().contains(lowercasedQuery) ||
            $0.city.lowercased().contains(lowercasedQuery) ||
            $0.country.lowercased().contains(lowercasedQuery)
        }.sorted { $0.code < $1.code }
    }
}

enum StationRepositoryError: Error {
    case fileNotFound
    case decodingError
}
