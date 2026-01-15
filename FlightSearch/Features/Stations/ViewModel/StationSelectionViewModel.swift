//
//  StationSelectionViewModel.swift
//  FlightSearch
//
//  Created by Claude Code on 22/12/2025.
//

import Foundation

@MainActor
@Observable
final class StationSelectionViewModel {
    var searchQuery: String = "" {
        didSet {
            debounceSearch()
        }
    }
    var filteredStations: [Station] = []
    var isLoading: Bool = false

    private let stationRepository: StationRepositoryProtocol
    private var stationsLoaded: Bool = false
    private var searchTask: Task<Void, Never>?

    init(stationRepository: StationRepositoryProtocol) {
        self.stationRepository = stationRepository
    }

    private func debounceSearch() {
        searchTask?.cancel()
        searchTask = Task {
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled else { return }
            await filterStations(query: searchQuery)
        }
    }

    private func ensureStationsLoaded() async {
        guard !stationsLoaded else { return }
        do {
            _ = try await stationRepository.loadStations()
            stationsLoaded = true
        } catch {
            print("Failed to load stations: \(error)")
        }
    }

    func filterStations(query: String) async {
        await ensureStationsLoaded()
        filteredStations = stationRepository.searchStations(query: query)
    }

    func loadAllStations() async {
        isLoading = true
        await ensureStationsLoaded()
        filteredStations = stationRepository.searchStations(query: "")
        isLoading = false
    }
}
