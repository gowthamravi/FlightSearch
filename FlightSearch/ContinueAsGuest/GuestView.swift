//
//  ContentView.swift
//  FlightSearch
//
//  Created by Gowtham on 31/10/2023.
//

import SwiftUI
import ServiceHandler

struct GuestView: View {
    @State private var isPresented = false
    @StateObject private var viewModel: FlightSearchViewModel

    init() {
        let service = FlightSearchingRepository(service: NetworkService())
        let flightRepo = FlightRepository(service: service)
        let stationRepo = StationRepository()
        let vm = FlightSearchViewModel(
            flightRepository: flightRepo,
            stationRepository: stationRepo
        )
        _viewModel = StateObject(wrappedValue: vm)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 30) {
                Spacer()
                    .frame(height: 30)
                Text("Flightly")
                    .font(.custom("Avenir-HeavyOblique", size: 30))
                    .foregroundColor(Color(red: 238/255, green: 119/255, blue: 70/255))
                Spacer()
                    .frame(height: 100)
                Image("banner")
                Spacer()
                Button("Continue") {
                    isPresented.toggle()
                }
                .buttonStyle(FlightlyButton())
            }
            .navigationDestination(isPresented: $isPresented) {
                MainView(viewModel: viewModel)
                    .navigationBarBackButtonHidden()
            }
        }
    }
}

#Preview {
    GuestView()
}

