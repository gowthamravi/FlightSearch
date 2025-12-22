//
//  Requests.swift
//  FlightSearch
//
//  Created by Gowtham on 01/11/2023.
//

import Foundation
import ServiceHandler


struct Header {
    static let headers = [
        "X-RapidAPI-Key": APIConfig.rapidAPIKey,
        "X-RapidAPI-Host": APIConfig.rapidAPIHost
    ]
}
struct Requests {
    struct AirportStation {
        static func lists() -> Request<Stations> {
            .init(
                url: .init(
                    baseURL: BaseURL.stationList,
                    path: "/stations.json"
                )!,
                httpMethod: .get, header: nil
            )
        }
    }
    
    struct FlightSearchAPI {
        static func searchFlight(details: FlightSearchRequest) -> Request<FlightSearchResponse> {
            .init(
                url: .init(baseURL: BaseURL.oneWaySearch, details: details)!,
                httpMethod: .get,
                header: Header.headers
            )
        }
    }
}
