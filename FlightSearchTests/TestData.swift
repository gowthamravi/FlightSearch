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
        city: "New Delhi"
    )

    static let sampleFlight: Flights = {
        let segment = Segments(
            segmentId: "seg-1",
            origin: Origin(
                code: "BOM",
                name: "Mumbai",
                cityCode: "BOM",
                cityName: "Mumbai",
                airportCode: "BOM",
                airportName: "Chhatrapati Shivaji International Airport"
            ),
            destination: Destination(
                code: "SYD",
                name: "Sydney",
                cityCode: "SYD",
                cityName: "Sydney",
                airportCode: "SYD",
                airportName: "Sydney Kingsford Smith International Airport"
            ),
            arrivedAt: "2024-01-15T18:00:00",
            departuredAt: "2024-01-15T06:00:00",
            includedCabinBaggage: IncludedCabinBaggage(pieces: 1, weight: 7, weightUnit: "kg"),
            includedCheckedBaggage: IncludedCheckedBaggage(pieces: 1, weight: 23, weightUnit: "kg"),
            flightNumber: "AI101",
            cabinClassName: "Economy",
            numberOfTechnicalStops: 0,
            duration: 720,
            operatingCarrier: OperatingCarrier(code: "AI", name: "Air India")
        )
        let bound = Bounds(boundId: "bound-1", segments: [segment])
        return Flights(tempId: "flight-1", bounds: [bound])
    }()

    static let sampleFlights: [Flights] = [sampleFlight]

    static let sampleStations: [String: Station] = [
        "BOM": mumbaiStation,
        "SYD": sydneyStation,
        "DEL": delhiStation
    ]
}

enum TestError: Error, LocalizedError {
    case networkError
    case serverError
    case noData

    var errorDescription: String? {
        switch self {
        case .networkError:
            return "Network connection failed"
        case .serverError:
            return "Server returned an error"
        case .noData:
            return "No data available"
        }
    }
}
