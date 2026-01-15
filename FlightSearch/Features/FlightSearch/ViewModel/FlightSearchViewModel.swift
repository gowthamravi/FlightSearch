//
//  FlightSearchViewModel.swift
//  FlightSearch
//
//  Created by Claude Code on 22/12/2025.
//

import Foundation

@MainActor
@Observable
final class FlightSearchViewModel {
    var origin: Station?
    var destination: Station?
    var departureDate: Date = Date()
    var passengers: PassengerCount = PassengerCount()
    var flights: [Flights] = []
    var isLoading: Bool = false
    var errorMessage: String?
    var selectedTripType: TripType = .oneWay

    enum TripType {
        case oneWay
        case roundTrip
    }

    private let flightRepository: FlightRepositoryProtocol
    private let stationRepository: StationRepositoryProtocol

    init(
        flightRepository: FlightRepositoryProtocol,
        stationRepository: StationRepositoryProtocol
    ) {
        self.flightRepository = flightRepository
        self.stationRepository = stationRepository
    }

    func loadStations() async {
        do {
            _ = try await stationRepository.loadStations()
        } catch {
            errorMessage = "Failed to load stations: \(error.localizedDescription)"
        }
    }

    func swapStations() {
        let temp = origin
        origin = destination
        destination = temp
    }

    func searchFlights() async {
        guard let origin = origin, let destination = destination else {
            errorMessage = "Please select both origin and destination"
            return
        }

        isLoading = true
        errorMessage = nil

        do {
            flights = try await flightRepository.searchFlights(
                origin: origin,
                destination: destination,
                departureDate: departureDate,
                passengers: passengers
            )
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }

    func updatePassengers(adults: Int, teens: Int, children: Int, infants: Int) {
        passengers = PassengerCount(
            adults: adults,
            teens: teens,
            children: children,
            infants: infants
        )
    }
}
