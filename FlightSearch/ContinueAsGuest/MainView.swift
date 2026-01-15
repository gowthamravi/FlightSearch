//
//  MainView.swift
//  FlightSearch
//
//  Created by Gowtham R on 29/02/24.
//

import SwiftUI
import ServiceHandler

struct MainView: View {
    @State private var viewModel: FlightSearchViewModel
    @State private var router = Router.shared

    init(viewModel: FlightSearchViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        TabView {
            FlightSearchView(viewModel: viewModel)
                .environment(router)
                .tabItem {
                    Label(
                        title: {  },
                        icon: { Image(systemName: "house") }
                    )
                }
            FavouriteView()
                .tabItem {
                    Label(
                        title: { },
                        icon: { Image(systemName: "suit.heart") }
                    )
                }
            FavouriteView()
                .tabItem {
                    Label(
                        title: { },
                        icon: { Image(systemName: "person.crop.circle") }
                    )
                }
        }
    }
}

#Preview {
    let service = FlightSearchingRepository(service: NetworkService())
    let flightRepo = FlightRepository(service: service)
    let stationRepo = StationRepository()
    let viewModel = FlightSearchViewModel(
        flightRepository: flightRepo,
        stationRepository: stationRepo
    )

    MainView(viewModel: viewModel)
}
