//
//  TestData.swift
//  FlightSearchTests
//

import Foundation
@testable import FlightSearch

enum TestData {
    static let mumbaiStation = Station(
        code: "BOM",
        name: "Mumbai",
        country: "India",
        city: "Mumbai"
    )

    static let sydneyStation = Station(
        code: "SYD",
        name: "Sydney",
        country: "Australia",
        city: "Sydney"
    )

    static let delhiStation = Station(
        code: "DEL",
        name: "Delhi",
        country: "India",
        city: "Delhi"
    )

    static let defaultPassengers = PassengerCount(
        adults: 1,
        teens: 0,
        children: 0,
        infants: 0
    )

    static let multiplePassengers = PassengerCount(
        adults: 2,
        teens: 1,
        children: 1,
        infants: 0
    )

    static let testStations: [String: Station] = [
        "BOM": mumbaiStation,
        "SYD": sydneyStation,
        "DEL": delhiStation
    ]
}
