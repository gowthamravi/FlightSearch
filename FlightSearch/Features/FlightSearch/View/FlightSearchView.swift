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
                Color(red: 0.949, green: 0.949, blue: 0.969)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 0) {
                        HeaderSection(viewModel: viewModel, showLoadingIndicator: $showLoadingIndicator)

                        OfferZoneSection()
                            .padding(.top, 20)

                        AddBoardingPassButton()
                            .padding(.top, 16)
                            .padding(.bottom, 20)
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

struct HeaderSection: View {
    @ObservedObject var viewModel: FlightSearchViewModel
    @Binding var showLoadingIndicator: Bool
    @State private var isFlightsPresented: Bool = false
    @State private var isErrorPresented: Bool = false

    private let stationRepository: StationRepositoryProtocol = StationRepository()

    var body: some View {
        ZStack(alignment: .top) {
            Color(red: 0, green: 0.522, blue: 1)
                .frame(height: 320)
                .ignoresSafeArea(edges: .top)

            VStack(spacing: 16) {
                HeaderBar()
                    .padding(.top, 8)

                TripTypeSelector(selectedTripType: $viewModel.selectedTripType)
                    .padding(.horizontal, 20)

                SearchCard(
                    viewModel: viewModel,
                    stationRepository: stationRepository,
                    showLoadingIndicator: $showLoadingIndicator,
                    isFlightsPresented: $isFlightsPresented,
                    isErrorPresented: $isErrorPresented
                )
                .padding(.horizontal, 20)
            }
        }
        .sheet(isPresented: $isFlightsPresented) {
            FlightsListView(flights: viewModel.flights, isPresented: $isFlightsPresented)
        }
        .sheet(isPresented: $isErrorPresented) {
            ContentUnAvailableCustomView(isPresented: $isErrorPresented)
        }
    }
}

struct HeaderBar: View {
    var body: some View {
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
                        .renderingMode(.template)
                        .frame(width: 24, height: 24)
                        .foregroundColor(.white)

                    Circle()
                        .fill(Color(red: 0.945, green: 0.169, blue: 0.169))
                        .frame(width: 6, height: 6)
                        .offset(x: 2, y: -2)
                }
            }
        }
        .padding(.horizontal, 20)
    }
}

struct TripTypeSelector: View {
    @Binding var selectedTripType: FlightSearchViewModel.TripType

    var body: some View {
        HStack(spacing: 0) {
            Button(action: {
                selectedTripType = .oneWay
            }) {
                Text("One Way")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(selectedTripType == .oneWay ? .white : Color(red: 0.024, green: 0.063, blue: 0.102))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(selectedTripType == .oneWay ? Color(red: 0, green: 0.522, blue: 1) : Color.clear)
                    .cornerRadius(90)
            }

            Button(action: {
                selectedTripType = .roundTrip
            }) {
                Text("Round Trip")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(selectedTripType == .roundTrip ? .white : Color(red: 0.024, green: 0.063, blue: 0.102))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(selectedTripType == .roundTrip ? Color(red: 0, green: 0.522, blue: 1) : Color.clear)
                    .cornerRadius(90)
            }
        }
        .padding(2)
        .background(Color.white)
        .cornerRadius(90)
    }
}

struct SearchCard: View {
    @ObservedObject var viewModel: FlightSearchViewModel
    let stationRepository: StationRepositoryProtocol
    @Binding var showLoadingIndicator: Bool
    @Binding var isFlightsPresented: Bool
    @Binding var isErrorPresented: Bool

    var body: some View {
        VStack(spacing: 12) {
            ZStack(alignment: .trailing) {
                VStack(spacing: 12) {
                    LocationField(
                        icon: "DepartureIcon",
                        label: "From",
                        value: viewModel.origin?.name ?? "Mumbai",
                        stationType: .origin,
                        stationRepository: stationRepository,
                        onSelect: { station in
                            viewModel.origin = station
                        }
                    )

                    LocationField(
                        icon: "ArrivalIcon",
                        label: "To",
                        value: viewModel.destination?.name ?? "Sydney",
                        stationType: .destination,
                        stationRepository: stationRepository,
                        onSelect: { station in
                            viewModel.destination = station
                        }
                    )
                }

                Button(action: {
                    viewModel.swapStations()
                }) {
                    ZStack {
                        Circle()
                            .fill(Color(red: 0, green: 0.522, blue: 1))
                            .frame(width: 40, height: 40)

                        Image("SwapArrowsIcon")
                            .resizable()
                            .renderingMode(.template)
                            .frame(width: 16, height: 16)
                            .foregroundColor(.white)
                    }
                }
                .padding(.trailing, 12)
            }

            HStack(spacing: 12) {
                DateField(
                    label: "Departure",
                    value: viewModel.departureDate.formatted(.dateTime.month().day().year()),
                    date: $viewModel.departureDate,
                    borderColor: Color(red: 0.937, green: 0.937, blue: 0.937)
                )

                if viewModel.selectedTripType == .roundTrip {
                    DateField(
                        label: "Add",
                        value: "Return Date",
                        date: .constant(Date()),
                        borderColor: Color(red: 0, green: 0.522, blue: 1)
                    )
                }
            }

            TravellersField(
                viewModel: viewModel
            )

            SearchFlightButton(action: {
                searchFlights()
            })
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(10)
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

struct LocationField: View {
    let icon: String
    let label: String
    let value: String
    let stationType: StationType
    let stationRepository: StationRepositoryProtocol
    let onSelect: (Station) -> Void
    @State private var isPresented: Bool = false

    var body: some View {
        Button(action: {
            isPresented = true
        }) {
            HStack(spacing: 12) {
                Image(icon)
                    .resizable()
                    .frame(width: 24, height: 24)

                VStack(alignment: .leading, spacing: 2) {
                    Text(label)
                        .font(.system(size: 10, weight: .regular))
                        .foregroundColor(Color(red: 0.451, green: 0.451, blue: 0.451))

                    Text(value)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(red: 0.024, green: 0.063, blue: 0.102))
                }

                Spacer()
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 11)
            .background(Color.white)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color(red: 0.937, green: 0.937, blue: 0.937), lineWidth: 1)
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

struct DateField: View {
    let label: String
    let value: String
    @Binding var date: Date
    let borderColor: Color
    @State private var isPresented: Bool = false

    var body: some View {
        Button(action: {
            isPresented = true
        }) {
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 10, weight: .regular))
                    .foregroundColor(Color(red: 0.451, green: 0.451, blue: 0.451))

                Text(value)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(red: 0.024, green: 0.063, blue: 0.102))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(Color.white)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(borderColor, lineWidth: 1)
            )
        }
        .sheet(isPresented: $isPresented) {
            SelectDateView(selectedDate: $date, isPresented: $isPresented)
                .navigationBarBackButtonHidden(true)
        }
    }
}

struct TravellersField: View {
    @ObservedObject var viewModel: FlightSearchViewModel
    @State private var isPresented: Bool = false

    var body: some View {
        Button(action: {
            isPresented = true
        }) {
            HStack(spacing: 12) {
                Image("TravellersIcon")
                    .resizable()
                    .frame(width: 24, height: 24)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Travellers")
                        .font(.system(size: 10, weight: .regular))
                        .foregroundColor(Color(red: 0.451, green: 0.451, blue: 0.451))

                    Text(passengerText())
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(red: 0.024, green: 0.063, blue: 0.102))
                }

                Spacer()
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 11)
            .background(Color.white)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color(red: 0.937, green: 0.937, blue: 0.937), lineWidth: 1)
            )
        }
        .sheet(isPresented: $isPresented) {
            PassengerSelectionSheet(
                isPresented: $isPresented,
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
        }
    }

    private func passengerText() -> String {
        if viewModel.passengers.total == 1 && viewModel.passengers.adults == 1 {
            return "1 Adult"
        } else {
            return "\(viewModel.passengers.total) Passengers"
        }
    }
}

struct SearchFlightButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("Search Flight")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color(red: 0, green: 0.522, blue: 1))
                .cornerRadius(10)
        }
    }
}

struct OfferZoneSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Offer Zone")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color(red: 0.024, green: 0.063, blue: 0.102))
                .padding(.horizontal, 20)

            Image("OfferBanner")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(height: 134)
                .cornerRadius(10)
                .padding(.horizontal, 20)
        }
    }
}

struct AddBoardingPassButton: View {
    var body: some View {
        Button(action: {}) {
            HStack {
                Text("ADD BOARDING PASS")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Color(red: 0, green: 0.522, blue: 1))

                Spacer()

                Image("AddIcon")
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: 24, height: 24)
                    .foregroundColor(Color(red: 0, green: 0.522, blue: 1))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(Color.white)
            .cornerRadius(70)
            .overlay(
                RoundedRectangle(cornerRadius: 70)
                    .stroke(Color(red: 0, green: 0.522, blue: 1), lineWidth: 1)
            )
        }
        .padding(.horizontal, 20)
    }
}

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
