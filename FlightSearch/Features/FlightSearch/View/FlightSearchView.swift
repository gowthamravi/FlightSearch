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
    @State private var viewModel: FlightSearchViewModel
    @Environment(Router.self) private var router
    @State private var showLoadingIndicator: Bool = false

    init(viewModel: FlightSearchViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        @Bindable var router = router
        NavigationStack(path: $router.path) {
            ZStack {
                // Background
                Color(UIColor.systemGroupedBackground)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 0) {
                        // Blue Header Section
                        HeaderSection(viewModel: viewModel)

                        // Search Card
                        SearchCardView(viewModel: viewModel, showLoadingIndicator: $showLoadingIndicator)
                            .padding(.horizontal, 16)
                            .offset(y: -40)

                        // Offer Zone
                        OfferZoneView()
                            .padding(.horizontal, 16)
                            .padding(.top, -20)

                        // Add Boarding Pass Button
                        AddBoardingPassButton()
                            .padding(.horizontal, 16)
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

// MARK: - Header Section
struct HeaderSection: View {
    @Bindable var viewModel: FlightSearchViewModel

    var body: some View {
        ZStack(alignment: .top) {
            // Blue background with curved bottom
            BlueHeaderBackground()

            VStack(spacing: 16) {
                // Top bar with profile and notification
                HStack {
                    // Profile Image
                    Image(systemName: "person.circle.fill")
                        .resizable()
                        .frame(width: 40, height: 40)
                        .foregroundColor(.white)
                        .background(Color.white.opacity(0.3))
                        .clipShape(Circle())

                    Spacer()

                    // Notification Bell
                    Button(action: {}) {
                        Image(systemName: "bell.fill")
                            .resizable()
                            .frame(width: 22, height: 24)
                            .foregroundColor(.white)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                // Trip Type Toggle
                TripTypeToggle(selectedTripType: $viewModel.selectedTripType)
                    .padding(.horizontal, 40)
                    .padding(.bottom, 60)
            }
        }
    }
}

// MARK: - Blue Header Background
struct BlueHeaderBackground: View {
    var body: some View {
        Rectangle()
            .fill(Color(red: 0, green: 0.52, blue: 1.0))
            .frame(height: 180)
            .overlay(
                // World map pattern overlay (optional decorative element)
                Image(systemName: "globe")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 300, height: 150)
                    .foregroundColor(.white.opacity(0.1))
                    .offset(x: 50, y: 20)
                , alignment: .topTrailing
            )
    }
}

// MARK: - Trip Type Toggle
struct TripTypeToggle: View {
    @Binding var selectedTripType: FlightSearchViewModel.TripType

    var body: some View {
        HStack(spacing: 0) {
            // One Way Button
            Button(action: {
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectedTripType = .oneWay
                }
            }) {
                Text("One Way")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(selectedTripType == .oneWay ? Color(red: 0, green: 0.52, blue: 1.0) : .white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(selectedTripType == .oneWay ? Color.white : Color.clear)
                    .cornerRadius(20, corners: [.topLeft, .bottomLeft])
            }

            // Round Trip Button
            Button(action: {
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectedTripType = .roundTrip
                }
            }) {
                Text("Round Trip")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(selectedTripType == .roundTrip ? Color(red: 0, green: 0.52, blue: 1.0) : .white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(selectedTripType == .roundTrip ? Color.white : Color.clear)
                    .cornerRadius(20, corners: [.topRight, .bottomRight])
            }
        }
        .background(Color.clear)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white, lineWidth: 1.5)
        )
    }
}

// MARK: - Search Card View
struct SearchCardView: View {
    @Bindable var viewModel: FlightSearchViewModel
    @Binding var showLoadingIndicator: Bool
    @State private var isPresented: Bool = false
    @State private var isErrorPresented: Bool = false

    private let stationRepository: StationRepositoryProtocol

    init(viewModel: FlightSearchViewModel, showLoadingIndicator: Binding<Bool>) {
        self.viewModel = viewModel
        self._showLoadingIndicator = showLoadingIndicator
        self.stationRepository = StationRepository()
    }

    var body: some View {
        VStack(spacing: 0) {
            // From/To Section with Swap Button
            HStack(alignment: .center, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    // From Station
                    AirportField(
                        label: "From",
                        airportName: viewModel.origin?.name ?? "Mumbai",
                        icon: "airplane.departure",
                        stationType: .origin,
                        stationRepository: stationRepository,
                        onSelect: { station in
                            viewModel.origin = station
                        }
                    )

                    Divider()
                        .padding(.vertical, 12)

                    // To Station
                    AirportField(
                        label: "To",
                        airportName: viewModel.destination?.name ?? "Sydney",
                        icon: "airplane.arrival",
                        stationType: .destination,
                        stationRepository: stationRepository,
                        onSelect: { station in
                            viewModel.destination = station
                        }
                    )
                }
                .padding(.trailing, 8)

                Spacer()

                // Swap Button
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        viewModel.swapStations()
                    }
                }) {
                    ZStack {
                        Circle()
                            .fill(Color(red: 0, green: 0.52, blue: 1.0))
                            .frame(width: 36, height: 36)

                        Image(systemName: "arrow.up.arrow.down")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                    }
                }
            }
            .padding(16)

            Divider()

            // Date Section
            HStack(spacing: 12) {
                // Departure Date
                DateField(
                    label: "Departure",
                    date: $viewModel.departureDate
                )

                if viewModel.selectedTripType == .roundTrip {
                    Divider()
                        .frame(height: 50)

                    // Return Date
                    ReturnDateField()
                }
            }
            .padding(16)

            Divider()

            // Travellers Section
            TravellerField(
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
            .padding(16)

            // Search Flight Button
            Button(action: {
                searchFlights()
            }) {
                Text("Search Flight")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color(red: 0, green: 0.52, blue: 1.0))
                    .cornerRadius(8)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 4)
        .sheet(isPresented: $isPresented) {
            FlightsListView(flights: viewModel.flights, isPresented: $isPresented)
        }
        .sheet(isPresented: $isErrorPresented) {
            ContentUnAvailableCustomView(isPresented: $isErrorPresented)
        }
    }

    private func searchFlights() {
        Task {
            showLoadingIndicator = true
            await viewModel.searchFlights()
            showLoadingIndicator = false
            if viewModel.errorMessage != nil {
                isErrorPresented = true
            } else {
                isPresented = true
            }
        }
    }
}

// MARK: - Airport Field
struct AirportField: View {
    let label: String
    let airportName: String
    let icon: String
    let stationType: StationType
    let stationRepository: StationRepositoryProtocol
    let onSelect: (Station) -> Void
    @State private var isPresented: Bool = false

    var body: some View {
        Button(action: {
            isPresented = true
        }) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(.gray)
                    .frame(width: 24)

                VStack(alignment: .leading, spacing: 4) {
                    Text(label)
                        .font(.system(size: 12))
                        .foregroundColor(.gray)

                    Text(airportName)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.black)
                }
            }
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

// MARK: - Date Field
struct DateField: View {
    let label: String
    @Binding var date: Date
    @State private var isPresented: Bool = false

    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM dd, yyyy"
        return formatter
    }

    var body: some View {
        Button(action: {
            isPresented = true
        }) {
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .font(.system(size: 12))
                    .foregroundColor(.gray)

                Text(dateFormatter.string(from: date))
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.black)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .sheet(isPresented: $isPresented) {
            SelectDateView(selectedDate: $date, isPresented: $isPresented)
                .navigationBarBackButtonHidden(true)
        }
    }
}

// MARK: - Return Date Field (Placeholder)
struct ReturnDateField: View {
    @State private var isPresented: Bool = false
    @State private var returnDate: Date = Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()

    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM dd, yyyy"
        return formatter
    }

    var body: some View {
        Button(action: {
            isPresented = true
        }) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Add")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)

                Text("Return Date")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .sheet(isPresented: $isPresented) {
            SelectDateView(selectedDate: $returnDate, isPresented: $isPresented)
                .navigationBarBackButtonHidden(true)
        }
    }
}

// MARK: - Traveller Field
struct TravellerField: View {
    let passengerCount: PassengerCount
    let onUpdate: (PassengerCount) -> Void
    @State private var isPresented: Bool = false

    var body: some View {
        Button(action: {
            isPresented = true
        }) {
            HStack(spacing: 12) {
                Image(systemName: "person.2")
                    .font(.system(size: 18))
                    .foregroundColor(.gray)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Travellers")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)

                    Text(passengerText())
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.black)
                }

                Spacer()

                Image(systemName: "chevron.down")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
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
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(red: 0, green: 0.52, blue: 1.0))
                }
                .padding()
            }

            DatePicker("Select Departure Date", selection: $selectedDate, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .tint(Color(red: 0, green: 0.52, blue: 1.0))
                .padding()

            Spacer()
        }
        .navigationTitle("Select Date")
    }
}

// MARK: - Offer Zone View
struct OfferZoneView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Offer Zone")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.black)

            // Offer Banner using the existing banner asset
            Image("banner")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(height: 120)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}

// MARK: - Add Boarding Pass Button
struct AddBoardingPassButton: View {
    var body: some View {
        Button(action: {
            // Add boarding pass action
        }) {
            HStack {
                Text("ADD BOARDING PASS")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.black)

                Spacer()

                Image(systemName: "plus")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.black)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.white)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
            )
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
    let service = FlightSearchingRepository(service: NetworkService())
    let flightRepo = FlightRepository(service: service)
    let stationRepo = StationRepository()
    let viewModel = FlightSearchViewModel(
        flightRepository: flightRepo,
        stationRepository: stationRepo
    )

    FlightSearchView(viewModel: viewModel)
        .environment(Router.shared)
}
