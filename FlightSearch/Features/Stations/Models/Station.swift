//
//  Station.swift
//  FlightSearch
//
//  Created by Gowtham on 01/11/2023.
//

import Foundation

enum StationType {
    case origin
    case destination
}

struct Station: Codable, Identifiable {
    var id: String { code }
    let code, name, country, city: String
}

struct Stations: Codable {
    let stations: [Station]
}
