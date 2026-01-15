//
//  FlightRepositoryProtocol.swift
//  FlightSearch
//
//  Created by Claude Code on 22/12/2025.
//

import Foundation

@MainActor
protocol FlightRepositoryProtocol {
    func searchFlights(
        origin: Station,
        destination: Station,
        departureDate: Date,
        passengers: PassengerCount
    ) async throws -> [Flights]
}

struct PassengerCount {
    let adults: Int
    let teens: Int
    let children: Int
    let infants: Int

    var total: Int {
        adults + teens + children + infants
    }

    init(adults: Int = 1, teens: Int = 0, children: Int = 0, infants: Int = 0) {
        self.adults = adults
        self.teens = teens
        self.children = children
        self.infants = infants
    }
}
