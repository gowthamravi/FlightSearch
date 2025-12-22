//
//  PassengerSelectionViewModel.swift
//  FlightSearch
//
//  Created by Claude Code on 22/12/2025.
//

import Foundation

@MainActor
final class PassengerSelectionViewModel: ObservableObject {
    @Published var adults: Int = 1
    @Published var teens: Int = 0
    @Published var children: Int = 0
    @Published var infants: Int = 0

    var totalPassengers: Int {
        adults + teens + children + infants
    }

    var passengerSummary: String {
        var components: [String] = []

        if adults > 0 {
            components.append("\(adults) Adult\(adults > 1 ? "s" : "")")
        }
        if teens > 0 {
            components.append("\(teens) Teen\(teens > 1 ? "s" : "")")
        }
        if children > 0 {
            components.append("\(children) Child\(children > 1 ? "ren" : "")")
        }
        if infants > 0 {
            components.append("\(infants) Infant\(infants > 1 ? "s" : "")")
        }

        return components.isEmpty ? "No passengers" : components.joined(separator: ", ")
    }

    var compactSummary: String {
        if totalPassengers == 1 && adults == 1 {
            return "1 Adult"
        } else {
            return "\(totalPassengers) Passenger\(totalPassengers > 1 ? "s" : "")"
        }
    }

    func incrementAdults() {
        adults += 1
    }

    func decrementAdults() {
        if adults > 1 {
            adults -= 1
        }
    }

    func incrementTeens() {
        teens += 1
    }

    func decrementTeens() {
        if teens > 0 {
            teens -= 1
        }
    }

    func incrementChildren() {
        children += 1
    }

    func decrementChildren() {
        if children > 0 {
            children -= 1
        }
    }

    func incrementInfants() {
        infants += 1
    }

    func decrementInfants() {
        if infants > 0 {
            infants -= 1
        }
    }

    func getPassengerCount() -> PassengerCount {
        PassengerCount(
            adults: adults,
            teens: teens,
            children: children,
            infants: infants
        )
    }

    func setPassengerCount(_ count: PassengerCount) {
        adults = count.adults
        teens = count.teens
        children = count.children
        infants = count.infants
    }
}
