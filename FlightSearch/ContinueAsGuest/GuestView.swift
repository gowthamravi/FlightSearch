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
            ZStack {
                Image("OnboardingBG")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    HStack {
                        Image("PlaneIcon")
                            .resizable()
                            .frame(width: 34, height: 34)
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 60)

                    Spacer()

                    VStack(alignment: .leading, spacing: 16) {
                        Text("Let's start a\ntrip with us")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                            .lineSpacing(4)

                        Text("The application will help you find the best flight tickets to various destinations in just an app!")
                            .font(.system(size: 14))
                            .foregroundColor(.white)
                            .opacity(0.9)
                            .lineSpacing(2)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)

                    Spacer()
                        .frame(height: 40)

                    Button(action: {
                        isPresented.toggle()
                    }) {
                        Text("Get Started")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color(red: 0, green: 133/255, blue: 1))
                            .cornerRadius(70)
                    }
                    .padding(.horizontal, 20)

                    Spacer()
                        .frame(height: 24)

                    HStack(spacing: 8) {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 8, height: 8)
                        Circle()
                            .fill(Color.white.opacity(0.5))
                            .frame(width: 8, height: 8)
                        Circle()
                            .fill(Color.white.opacity(0.5))
                            .frame(width: 8, height: 8)
                    }

                    Spacer()
                        .frame(height: 50)
                }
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
