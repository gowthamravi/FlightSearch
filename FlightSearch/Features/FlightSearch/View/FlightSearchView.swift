//
//  FlightSearchView.swift
//  FlightSearch
//
//  Created by Gowtham on 03/11/2023.
//

import SwiftUI
import ServiceHandler
import ActivityIndicatorView

// MARK: - Design Constants
private enum DesignConstants {
    static let primaryBlue = Color(red: 0, green: 0.522, blue: 1)
    static let backgroundGray = Color(red: 0.949, green: 0.949, blue: 0.969)
    static let cardCornerRadius: CGFloat = 16
    static let buttonCornerRadius: CGFloat = 24
    static let horizontalPadding: CGFloat = 20
}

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
                DesignConstants.backgroundGray
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 0) {
                        // Blue Header Section
                        HeaderSection(viewModel: viewModel)

                        // Search Card
                        SearchCardView(viewModel: viewModel, showLoadingIndicator: $showLoadingIndicator)
                            .padding(.horizontal, DesignConstants.horizontalPadding)
                            .offset(y: -60)

                        // Offer Zone
                        OfferZoneView()
                            .padding(.horizontal, DesignConstants.horizontalPadding)
                            .padding(.top, -40)

                        Spacer(minLength: 100)
                    }
                }

                if showLoadingIndicator {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                    ActivityIndicatorView(isVisible: $showLoadingIndicator, type: .default())
                        .frame(width: 50, height: 50)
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
            // Blue Background with curve
            BlueHeaderBackground()

            VStack(spacing: 16) {
                // Top bar with profile and notification
                HeaderTopBar()
                    .padding(.horizontal, DesignConstants.horizontalPadding)
                    .padding(.top, 8)

                // Trip Type Selector
                TripTypeSelector(selectedTripType: $viewModel.selectedTripType)
                    .padding(.horizontal, DesignConstants.horizontalPadding)
                    .padding(.top, 8)
            }
        }
    }
}

// MARK: - Blue Header Background
struct BlueHeaderBackground: View {
    var body: some View {
        ZStack {
            DesignConstants.primaryBlue

            // Decorative world map pattern (subtle)
            WorldMapPattern()
                .opacity(0.1)
        }
        .frame(height: 200)
        .clipShape(HeaderCurve())
    }
}

// MARK: - World Map Pattern (Decorative)
struct WorldMapPattern: View {
    var body: some View {
        GeometryReader { geometry in
            Path { path in
                // Simplified world map dots pattern
                let dotSize: CGFloat = 2
                let spacing: CGFloat = 8
                let rows = Int(geometry.size.height / spacing)
                let cols = Int(geometry.size.width / spacing)

                for row in 0..<rows {
                    for col in 0..<cols {
                        // Create a pseudo-random pattern based on position
                        let shouldDraw = (row + col) % 3 == 0 || (row * col) % 7 == 0
                        if shouldDraw {
                            let x = CGFloat(col) * spacing + spacing / 2
                            let y = CGFloat(row) * spacing + spacing / 2
                            path.addEllipse(in: CGRect(x: x, y: y, width: dotSize, height: dotSize))
                        }
                    }
                }
            }
            .fill(Color.white)
        }
    }
}

// MARK: - Header Curve Shape
struct HeaderCurve: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: .zero)
        path.addLine(to: CGPoint(x: rect.maxX, y: 0))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - 40))
        path.addQuadCurve(
            to: CGPoint(x: 0, y: rect.maxY - 40),
            control: CGPoint(x: rect.midX, y: rect.maxY + 20)
        )
        path.closeSubpath()
        return path
    }
}

// MARK: - Header Top Bar
struct HeaderTopBar: View {
    var body: some View {
        HStack {
            // Profile Picture
            Circle()
                .fill(Color.white.opacity(0.3))
                .frame(width: 36, height: 36)
                .overlay(
                    Image(systemName: "person.fill")
                        .foregroundColor(.white)
                        .font(.system(size: 18))
                )

            Spacer()

            // Notification Bell
            Button(action: {}) {
                Image(systemName: "bell.fill")
                    .foregroundColor(.white)
                    .font(.system(size: 20))
            }
        }
    }
}

// MARK: - Trip Type Selector
struct TripTypeSelector: View {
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
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(selectedTripType == .oneWay ? DesignConstants.primaryBlue : .white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(selectedTripType == .oneWay ? Color.white : Color.clear)
                    .cornerRadius(20)
            }

            // Round Trip Button
            Button(action: {
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectedTripType = .roundTrip
                }
            }) {
                Text("Round Trip")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(selectedTripType == .roundTrip ? DesignConstants.primaryBlue : .white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(selectedTripType == .roundTrip ? Color.white : Color.clear)
                    .cornerRadius(20)
            }
        }
        .padding(4)
        .background(Color.white.opacity(0.2))
        .cornerRadius(24)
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
            HStack(alignment: .center, spacing: 12) {
                VStack(spacing: 0) {
                    // From Station
                    StationFieldView(
                        label: "From",
                        stationName: viewModel.origin?.name ?? "Mumbai",
                        iconName: "airplane.departure",
                        stationType: .origin,
                        stationRepository: stationRepository,
                        onSelect: { station in
                            viewModel.origin = station
                        }
                    )

                    Divider()
                        .padding(.leading, 40)

                    // To Station
                    StationFieldView(
                        label: "To",
                        stationName: viewModel.destination?.name ?? "Sydney",
                        iconName: "airplane.arrival",
                        stationType: .destination,
                        stationRepository: stationRepository,
                        onSelect: { station in
                            viewModel.destination = station
                        }
                    )
                }

                // Swap Button
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        viewModel.swapStations()
                    }
                }) {
                    ZStack {
                        Circle()
                            .fill(DesignConstants.primaryBlue.opacity(0.1))
                            .frame(width: 40, height: 40)
                        Image(systemName: "arrow.up.arrow.down")
                            .foregroundColor(DesignConstants.primaryBlue)
                            .font(.system(size: 16, weight: .semibold))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)

            Divider()
                .padding(.horizontal, 16)

            // Date Section
            HStack(spacing: 0) {
                // Departure Date
                DateFieldView(
                    label: "Departure",
                    date: $viewModel.departureDate,
                    showAddButton: false
                )

                Divider()
                    .frame(height: 50)

                // Return Date (or Add button)
                if viewModel.selectedTripType == .roundTrip {
                    DateFieldView(
                        label: "Return Date",
                        date: .constant(Date()),
                        showAddButton: false
                    )
                } else {
                    AddReturnDateView()
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)

            Divider()
                .padding(.horizontal, 16)

            // Travellers Section
            TravellersFieldView(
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
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            // Search Flight Button
            Button(action: {
                searchFlights()
            }) {
                Text("Search Flight")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(DesignConstants.primaryBlue)
                    .cornerRadius(24)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .background(Color.white)
        .cornerRadius(DesignConstants.cardCornerRadius)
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

// MARK: - Station Field View
struct StationFieldView: View {
    let label: String
    let stationName: String
    let iconName: String
    let stationType: StationType
    let stationRepository: StationRepositoryProtocol
    let onSelect: (Station) -> Void
    @State private var isPresented: Bool = false

    var body: some View {
        Button(action: {
            isPresented = true
        }) {
            HStack(spacing: 12) {
                Image(systemName: iconName)
                    .foregroundColor(DesignConstants.primaryBlue)
                    .font(.system(size: 18))
                    .frame(width: 24)

                VStack(alignment: .leading, spacing: 2) {
                    Text(label)
                        .font(.system(size: 10))
                        .foregroundColor(.gray)
                    Text(stationName)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.black)
                }

                Spacer()
            }
            .padding(.vertical, 12)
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

// MARK: - Date Field View
struct DateFieldView: View {
    let label: String
    @Binding var date: Date
    let showAddButton: Bool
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
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 10))
                    .foregroundColor(.gray)
                Text(dateFormatter.string(from: date))
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 8)
        }
        .sheet(isPresented: $isPresented) {
            SelectDateView(selectedDate: $date, isPresented: $isPresented)
                .navigationBarBackButtonHidden(true)
        }
    }
}

// MARK: - Add Return Date View
struct AddReturnDateView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Add")
                .font(.system(size: 10))
                .foregroundColor(.gray)
            Text("Return Date")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.black)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 8)
    }
}

// MARK: - Travellers Field View
struct TravellersFieldView: View {
    let passengerCount: PassengerCount
    let onUpdate: (PassengerCount) -> Void
    @State private var isPresented: Bool = false

    var body: some View {
        Button(action: {
            isPresented = true
        }) {
            HStack(spacing: 12) {
                Image(systemName: "person.fill")
                    .foregroundColor(DesignConstants.primaryBlue)
                    .font(.system(size: 18))
                    .frame(width: 24)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Travellers")
                        .font(.system(size: 10))
                        .foregroundColor(.gray)
                    Text(passengerText())
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.black)
                }

                Spacer()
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
                        .foregroundColor(DesignConstants.primaryBlue)
                        .fontWeight(.semibold)
                }
                .padding()
            }

            DatePicker("Select Departure Date", selection: $selectedDate, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .tint(DesignConstants.primaryBlue)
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
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.black)

            // Offer Banner using asset
            Image("banner")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(height: 120)
                .cornerRadius(12)
                .clipped()

            // Add Boarding Pass Button
            Button(action: {}) {
                HStack {
                    Text("ADD BOARDING PASS")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.black)
                        .tracking(0.5)

                    Spacer()

                    Image(systemName: "plus")
                        .foregroundColor(.black)
                        .font(.system(size: 14, weight: .medium))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.white)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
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
