//
//  StationSelectionViewModel.swift
//  FlightSearch
//
//  Created by Claude Code on 22/12/2025.
//

import Foundation
import Combine

@MainActor
final class StationSelectionViewModel: ObservableObject {
    @Published var searchQuery: String = ""
    @Published var filteredStations: [Station] = []
    @Published var isLoading: Bool = false

    private let stationRepository: StationRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()
    private var stationsLoaded: Bool = false

    init(stationRepository: StationRepositoryProtocol) {
        self.stationRepository = stationRepository
        setupSearchObserver()
    }

    private func setupSearchObserver() {
        $searchQuery
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .sink { [weak self] query in
                Task { @MainActor in
                    await self?.filterStations(query: query)
                }
            }
            .store(in: &cancellables)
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
