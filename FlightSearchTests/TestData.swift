//
//  TestData.swift
//  FlightSearchTests
//

import Foundation
@testable import FlightSearch

enum TestData {
    static func makeStation(
        code: String = "BOM",
        name: String = "Mumbai Airport",
        country: String = "India",
        city: String = "Mumbai"
    ) -> Station {
        Station(
            code: code,
            name: name,
            country: country,
            city: city
        )
    }

    static let mumbaiStation = makeStation(
        code: "BOM",
        name: "Chhatrapati Shivaji Maharaj International Airport",
        country: "India",
        city: "Mumbai"
    )

    static let delhiStation = makeStation(
        code: "DEL",
        name: "Indira Gandhi International Airport",
        country: "India",
        city: "Delhi"
    )

    static let sydneyStation = makeStation(
        code: "SYD",
        name: "Sydney Airport",
        country: "Australia",
        city: "Sydney"
    )

    static let londonStation = makeStation(
        code: "LHR",
        name: "Heathrow Airport",
        country: "United Kingdom",
        city: "London"
    )

    static let allStations = [mumbaiStation, delhiStation, sydneyStation, londonStation]
}
