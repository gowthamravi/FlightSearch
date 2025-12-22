//
//  FlightSearchView.swift
//  FlightSearch
//
//  Created by Gowtham on 03/11/2023.
//

import SwiftUI
import ServiceHandler
import ActivityIndicatorView

struct FlightSearchView: View {
    @EnvironmentObject private var flight: FlightSearch
    @EnvironmentObject private var router: Router
    @State private var showLoadingIndicator: Bool = false
    @State private var selectedTripType: TripType = .oneWay

    enum TripType {
        case oneWay
        case roundTrip
    }

    var body: some View {
        NavigationStack(path: $router.path) {
            ZStack {
                // Background color for header section
                Color.blue
                    .edgesIgnoringSafeArea(.top)

                VStack(spacing: 0) {
                    // Header Section
                    HeaderView()
                        .padding(.horizontal)
                        .padding(.top, 10)

                    // Trip Type Selector
                    TripTypeSelector(selectedTripType: $selectedTripType)
                        .padding(.horizontal)
                        .padding(.top, 20)

                    // Main Content
                    ScrollView {
                        VStack(spacing: 20) {
                            // Search Card
                            SearchCardView(selectedTripType: $selectedTripType, showLoadingIndicator: $showLoadingIndicator)
                                .environmentObject(flight)

                            // Offer Zone Section
                            OfferZoneView()
                        }
                        .padding(.horizontal)
                        .padding(.top, 20)
                    }
                    .background(Color(UIColor.systemGroupedBackground))
                }

                if showLoadingIndicator {
                    ActivityIndicatorView(isVisible: $showLoadingIndicator, type: .default())
                        .frame(width: 40, height: 40)
                        .foregroundColor(.blue)
                }
            }
        }
    }
}

// MARK: - Header View
struct HeaderView: View {
    var body: some View {
        HStack {
            // Profile Picture
            Image(systemName: "person.circle.fill")
                .resizable()
                .frame(width: 40, height: 40)
                .foregroundColor(.white)

            Spacer()

            // Notification Bell
            Button(action: {
                // Notification action
            }) {
                Image(systemName: "bell.fill")
                    .resizable()
                    .frame(width: 24, height: 24)
                    .foregroundColor(.white)
            }
        }
    }
}

// MARK: - Trip Type Selector
struct TripTypeSelector: View {
    @Binding var selectedTripType: FlightSearchView.TripType

    var body: some View {
        HStack(spacing: 0) {
            // One Way Button
            Button(action: {
                selectedTripType = .oneWay
            }) {
                Text("One Way")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(selectedTripType == .oneWay ? .blue : .white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(selectedTripType == .oneWay ? Color.white : Color.clear)
                    .cornerRadius(20, corners: [.topLeft, .bottomLeft])
            }

            // Round Trip Button
            Button(action: {
                selectedTripType = .roundTrip
            }) {
                Text("Round Trip")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(selectedTripType == .roundTrip ? .blue : .white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(selectedTripType == .roundTrip ? Color.white : Color.clear)
                    .cornerRadius(20, corners: [.topRight, .bottomRight])
            }
        }
        .background(Color.clear)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white, lineWidth: 1)
        )
    }
}

// MARK: - Search Card View
struct SearchCardView: View {
    @Binding var selectedTripType: FlightSearchView.TripType
    @Binding var showLoadingIndicator: Bool
    @EnvironmentObject private var flight: FlightSearch
    @State private var isPresented: Bool = false
    @State private var isErrorPresented: Bool = false

    var body: some View {
        VStack(spacing: 16) {
            // From/To Section with Swap Button
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 12) {
                    // From Station
                    StationRowView(
                        icon: "airplane.departure",
                        label: "From",
                        stationName: flight.origin?.name ?? "Mumbai",
                        stationType: .origin
                    )

                    Divider()

                    // To Station
                    StationRowView(
                        icon: "location.fill",
                        label: "To",
                        stationName: flight.destination?.name ?? "Sydney",
                        stationType: .destination
                    )
                }

                // Swap Button
                Button(action: {
                    swapStations()
                }) {
                    Image(systemName: "arrow.up.arrow.down.circle.fill")
                        .resizable()
                        .frame(width: 32, height: 32)
                        .foregroundColor(.blue)
                        .background(Color.white)
                        .clipShape(Circle())
                }
                .padding(.top, 20)
            }

            Divider()

            // Date Section
            HStack(spacing: 12) {
                // Depart Date
                DateRowView(
                    label: "Depart",
                    isReturnDate: false
                )
                .environmentObject(flight)

                if selectedTripType == .roundTrip {
                    // Return Date
                    DateRowView(
                        label: "Return Date",
                        isReturnDate: true
                    )
                    .environmentObject(flight)
                }
            }

            Divider()

            // Passenger Section
            PassengerRowView()
                .environmentObject(flight)

            // Search Flight Button
            Button(action: {
                searchFlights()
            }) {
                Text("Search Flight")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.blue)
                    .cornerRadius(8)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
        .sheet(isPresented: $isPresented) {
            FlightsListView(flights: flight.flights, isPresented: $isPresented)
        }
        .sheet(isPresented: $isErrorPresented) {
            ContentUnAvailableCustomView(isPresented: $isErrorPresented)
        }
    }

    private func swapStations() {
        let temp = flight.origin
        flight.origin = flight.destination
        flight.destination = temp
    }

    private func searchFlights() {
        Task {
            do {
                showLoadingIndicator = true
                try await flight.searchFlight()
                isPresented = true
                showLoadingIndicator = false
            } catch {
                showLoadingIndicator = false
                isErrorPresented = true
            }
        }
    }
}

// MARK: - Station Row View
struct StationRowView: View {
    let icon: String
    let label: String
    let stationName: String
    let stationType: StationType
    @State private var isPresented: Bool = false
    @EnvironmentObject private var flight: FlightSearch

    var body: some View {
        Button(action: {
            isPresented = true
        }) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundColor(.gray)
                    .frame(width: 24)

                VStack(alignment: .leading, spacing: 2) {
                    Text(label)
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                    Text(stationName)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.black)
                }

                Spacer()
            }
        }
        .sheet(isPresented: $isPresented) {
            StationListView(isPresented: $isPresented, stationType: stationType)
                .environmentObject(flight)
        }
    }
}

// MARK: - Date Row View
struct DateRowView: View {
    let label: String
    let isReturnDate: Bool
    @State private var isPresented: Bool = false
    @EnvironmentObject var flight: FlightSearch

    var body: some View {
        Button(action: {
            isPresented = true
        }) {
            HStack(spacing: 8) {
                Image(systemName: "calendar")
                    .foregroundColor(.gray)
                    .frame(width: 24)

                VStack(alignment: .leading, spacing: 2) {
                    Text(label)
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                    Text(isReturnDate ? "Select Date" : flight.fromDate.toString)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.black)
                }

                Spacer()
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 12)
            .background(Color(UIColor.systemGray6))
            .cornerRadius(8)
        }
        .sheet(isPresented: $isPresented) {
            SelectDateView(selectedDate: $flight.fromDate, isPresented: $isPresented)
                .navigationBarBackButtonHidden(true)
        }
    }
}

// MARK: - Passenger Row View
struct PassengerRowView: View {
    @State private var isPresented: Bool = false
    @EnvironmentObject var flight: FlightSearch

    var body: some View {
        Button(action: {
            isPresented = true
        }) {
            HStack(spacing: 12) {
                Image(systemName: "person.fill")
                    .foregroundColor(.gray)
                    .frame(width: 24)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Passengers")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                    Text(passengerText())
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.black)
                }

                Spacer()
            }
        }
        .sheet(isPresented: $isPresented) {
            Passengers(isPresented: $isPresented, passengerList: $flight.passengersList)
                .navigationBarBackButtonHidden(true)
        }
    }

    private func passengerText() -> String {
        let total = flight.passengersList.adult +
                   flight.passengersList.teen +
                   flight.passengersList.childrens +
                   flight.passengersList.infants

        if total == 1 {
            return "1 Adult"
        } else {
            return "\(total) Passengers"
        }
    }
}

// MARK: - Offer Zone View
struct OfferZoneView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Offer Zone")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.black)

            // Offer Banner
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.blue.opacity(0.6), Color.cyan.opacity(0.4)]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(height: 150)

                VStack {
                    Text("Special Offers")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                    Text("Save up to 50% on flights")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.9))
                }
            }

            // Add Boarding Pass Button
            Button(action: {
                // Add boarding pass action
            }) {
                HStack {
                    Text("ADD BOARDING PASS")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.blue)

                    Spacer()

                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.blue)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.blue, lineWidth: 1)
                )
            }
        }
    }
}

// MARK: - Corner Radius Extension
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

#Preview {
    FlightSearchView()
        .environmentObject(FlightSearch(service: FlightSearchingService(service: NetworkService())))
        .environmentObject(Router.shared)
}
