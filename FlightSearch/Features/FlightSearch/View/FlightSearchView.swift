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
    @StateObject private var viewModel: FlightSearchViewModel
    @EnvironmentObject private var router: Router
    @State private var showLoadingIndicator: Bool = false

    init(viewModel: FlightSearchViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack(path: $router.path) {
            ZStack {
                Color(hex: "F2F2F7")
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 0) {
                        HeaderSection(selectedTripType: $viewModel.selectedTripType)

                        SearchCard(viewModel: viewModel, showLoadingIndicator: $showLoadingIndicator)
                            .padding(.horizontal, 20)
                            .offset(y: -60)

                        OfferSection()
                            .padding(.horizontal, 20)
                            .padding(.top, -40)

                        AddBoardingPassButton()
                            .padding(.horizontal, 20)
                            .padding(.top, 16)
                            .padding(.bottom, 32)
                    }
                }

                if showLoadingIndicator {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                    ActivityIndicatorView(isVisible: $showLoadingIndicator, type: .default())
                        .frame(width: 40, height: 40)
                        .foregroundColor(.white)
                }
            }
            .navigationBarHidden(true)
        }
    }
}

// MARK: - Header Section
struct HeaderSection: View {
    @Binding var selectedTripType: FlightSearchViewModel.TripType

    var body: some View {
        ZStack(alignment: .top) {
            Color(hex: "0085FF")
                .frame(height: 240)
                .ignoresSafeArea(edges: .top)

            VStack(spacing: 16) {
                HStack {
                    Image("ProfileImage")
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 36, height: 36)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.white, lineWidth: 1))

                    Spacer()

                    Button(action: {}) {
                        ZStack(alignment: .topTrailing) {
                            Image("NotificationIcon")
                                .resizable()
                                .frame(width: 24, height: 24)

                            Circle()
                                .fill(Color(hex: "F12B2B"))
                                .frame(width: 6, height: 6)
                                .offset(x: 2, y: -2)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 50)

                TripTypeSelector(selectedTripType: $selectedTripType)
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
            }
        }
        .frame(height: 200)
    }
}

// MARK: - Trip Type Selector
struct TripTypeSelector: View {
    @Binding var selectedTripType: FlightSearchViewModel.TripType

    var body: some View {
        HStack(spacing: 0) {
            Button(action: { selectedTripType = .oneWay }) {
                Text("One Way")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(selectedTripType == .oneWay ? Color(hex: "0085FF") : Color(hex: "06101A"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(selectedTripType == .oneWay ? Color.white : Color.clear)
                    .cornerRadius(90)
            }

            Button(action: { selectedTripType = .roundTrip }) {
                Text("Round Trip")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(selectedTripType == .roundTrip ? Color(hex: "0085FF") : Color(hex: "06101A"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(selectedTripType == .roundTrip ? Color.white : Color.clear)
                    .cornerRadius(90)
            }
        }
        .padding(2)
        .background(Color.white.opacity(0.3))
        .cornerRadius(90)
    }
}

// MARK: - Search Card
struct SearchCard: View {
    @ObservedObject var viewModel: FlightSearchViewModel
    @Binding var showLoadingIndicator: Bool
    @State private var isFlightsPresented: Bool = false
    @State private var isErrorPresented: Bool = false

    private let stationRepository: StationRepositoryProtocol = StationRepository()

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 12) {
                ZStack(alignment: .trailing) {
                    VStack(spacing: 12) {
                        FromToField(
                            iconName: "DepartureIcon",
                            label: "From",
                            value: viewModel.origin?.name ?? "Mumbai",
                            stationType: .origin,
                            stationRepository: stationRepository,
                            onSelect: { viewModel.origin = $0 }
                        )

                        FromToField(
                            iconName: "ArrivalIcon",
                            label: "To",
                            value: viewModel.destination?.name ?? "Sydney",
                            stationType: .destination,
                            stationRepository: stationRepository,
                            onSelect: { viewModel.destination = $0 }
                        )
                    }

                    SwapButton(action: { viewModel.swapStations() })
                        .padding(.trailing, 12)
                }

                HStack(spacing: 14) {
                    DateField(
                        label: "Departure",
                        value: viewModel.departureDate.toString,
                        date: $viewModel.departureDate,
                        hasBlueBorder: false
                    )

                    ReturnDateField()
                }

                TravellersField(
                    passengerCount: viewModel.passengers,
                    onUpdate: { passengers in
                        viewModel.updatePassengers(
                            adults: passengers.adults,
                            teens: passengers.teens,
                            children: passengers.children,
                            infants: passengers.infants
                        )
                    }
                )

                SearchFlightButton(action: searchFlights)
            }
            .padding(20)
        }
        .background(Color.white)
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 4)
        .sheet(isPresented: $isFlightsPresented) {
            FlightsListView(flights: viewModel.flights, isPresented: $isFlightsPresented)
        }
        .sheet(isPresented: $isErrorPresented) {
            ContentUnAvailableCustomView(isPresented: $isErrorPresented)
        }
    }

    private func searchFlights() {
        Task {
            do {
                showLoadingIndicator = true
                try await viewModel.searchFlights()
                isFlightsPresented = true
                showLoadingIndicator = false
            } catch {
                showLoadingIndicator = false
                isErrorPresented = true
            }
        }
    }
}

// MARK: - From/To Field
struct FromToField: View {
    let iconName: String
    let label: String
    let value: String
    let stationType: StationType
    let stationRepository: StationRepositoryProtocol
    let onSelect: (Station) -> Void
    @State private var isPresented: Bool = false

    var body: some View {
        Button(action: { isPresented = true }) {
            HStack(spacing: 12) {
                Image(iconName)
                    .resizable()
                    .frame(width: 24, height: 24)

                VStack(alignment: .leading, spacing: 2) {
                    Text(label)
                        .font(.system(size: 12))
                        .foregroundColor(Color(hex: "737373"))
                    Text(value)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(hex: "06101A"))
                }

                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color(hex: "EFEFEF"), lineWidth: 1)
            )
        }
        .sheet(isPresented: $isPresented) {
            StationListView(
                stationRepository: stationRepository,
                isPresented: $isPresented,
                stationType: stationType,
                onSelect: onSelect
            )
        }
    }
}

// MARK: - Swap Button
struct SwapButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(Color(hex: "0085FF"))
                    .frame(width: 40, height: 40)

                Image("SwapIcon")
                    .resizable()
                    .frame(width: 16, height: 16)
            }
        }
    }
}

// MARK: - Date Field
struct DateField: View {
    let label: String
    let value: String
    @Binding var date: Date
    let hasBlueBorder: Bool
    @State private var isPresented: Bool = false

    var body: some View {
        Button(action: { isPresented = true }) {
            HStack(spacing: 12) {
                Image("ArrivalIcon")
                    .resizable()
                    .frame(width: 24, height: 24)

                VStack(alignment: .leading, spacing: 2) {
                    Text(label)
                        .font(.system(size: 12))
                        .foregroundColor(Color(hex: "737373"))
                    Text(value)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(hex: "06101A"))
                }

                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(hasBlueBorder ? Color(hex: "0085FF") : Color(hex: "EFEFEF"), lineWidth: 1)
            )
        }
        .sheet(isPresented: $isPresented) {
            SelectDateView(selectedDate: $date, isPresented: $isPresented)
        }
    }
}

// MARK: - Return Date Field
struct ReturnDateField: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Add")
                .font(.system(size: 12))
                .foregroundColor(Color(hex: "737373"))
            Text("Return Date")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(hex: "06101A"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white)
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color(hex: "0085FF"), lineWidth: 1)
        )
    }
}

// MARK: - Travellers Field
struct TravellersField: View {
    let passengerCount: PassengerCount
    let onUpdate: (PassengerCount) -> Void
    @State private var isPresented: Bool = false

    var body: some View {
        Button(action: { isPresented = true }) {
            HStack(spacing: 12) {
                Image("TravellersIcon")
                    .resizable()
                    .frame(width: 24, height: 24)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Travellers")
                        .font(.system(size: 12))
                        .foregroundColor(Color(hex: "737373"))
                    Text(passengerText())
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(hex: "06101A"))
                }

                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color(hex: "EFEFEF"), lineWidth: 1)
            )
        }
        .sheet(isPresented: $isPresented) {
            PassengerSelectionSheet(
                isPresented: $isPresented,
                passengerCount: passengerCount,
                onUpdate: onUpdate
            )
        }
    }

    private func passengerText() -> String {
        if passengerCount.total == 1 && passengerCount.adults == 1 {
            return "1 Adult"
        } else {
            return "\(passengerCount.total) Passengers"
        }
    }
}

// MARK: - Search Flight Button
struct SearchFlightButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("Search Flight")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color(hex: "0085FF"))
                .cornerRadius(10)
        }
    }
}

// MARK: - Offer Section
struct OfferSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Offer Zone")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Color(hex: "06101A"))

            Image("OfferBanner")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(height: 134)
                .cornerRadius(10)
                .clipped()
        }
    }
}

// MARK: - Add Boarding Pass Button
struct AddBoardingPassButton: View {
    var body: some View {
        Button(action: {}) {
            HStack {
                Text("ADD BOARDING PASS")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(hex: "0085FF"))

                Spacer()

                Image("AddIcon")
                    .resizable()
                    .frame(width: 24, height: 24)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.white)
            .cornerRadius(70)
            .overlay(
                RoundedRectangle(cornerRadius: 70)
                    .stroke(Color(hex: "0085FF"), lineWidth: 1)
            )
        }
    }
}

// MARK: - Passenger Selection Sheet
struct PassengerSelectionSheet: View {
    @Binding var isPresented: Bool
    let passengerCount: PassengerCount
    let onUpdate: (PassengerCount) -> Void

    @State private var passengerTuple: (adult: Int, teen: Int, childrens: Int, infants: Int)

    init(isPresented: Binding<Bool>, passengerCount: PassengerCount, onUpdate: @escaping (PassengerCount) -> Void) {
        self._isPresented = isPresented
        self.passengerCount = passengerCount
        self.onUpdate = onUpdate
        self._passengerTuple = State(initialValue: (
            adult: passengerCount.adults,
            teen: passengerCount.teens,
            childrens: passengerCount.children,
            infants: passengerCount.infants
        ))
    }

    var body: some View {
        Passengers(
            isPresented: $isPresented,
            passengerList: Binding(
                get: { passengerTuple },
                set: { newValue in
                    passengerTuple = newValue
                    let updatedCount = PassengerCount(
                        adults: newValue.adult,
                        teens: newValue.teen,
                        children: newValue.childrens,
                        infants: newValue.infants
                    )
                    onUpdate(updatedCount)
                }
            )
        )
        .navigationBarBackButtonHidden(true)
    }
}

// MARK: - Select Date View
struct SelectDateView: View {
    @Binding var selectedDate: Date
    @Binding var isPresented: Bool

    var body: some View {
        VStack {
            HStack {
                Spacer()
                Button {
                    isPresented.toggle()
                } label: {
                    Text("Done")
                }
                .padding()
            }

            DatePicker("Select Departure Date", selection: $selectedDate, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .padding()

            Spacer()
        }
        .navigationTitle("Select Date")
    }
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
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
    let service = FlightSearchingRepository(service: NetworkService())
    let flightRepo = FlightRepository(service: service)
    let stationRepo = StationRepository()
    let viewModel = FlightSearchViewModel(
        flightRepository: flightRepo,
        stationRepository: stationRepo
    )

    FlightSearchView(viewModel: viewModel)
        .environmentObject(Router.shared)
}
