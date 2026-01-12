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
                Color.flightlyBackground
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 0) {
                        HeaderSection(viewModel: viewModel)

                        SearchCardView(viewModel: viewModel, showLoadingIndicator: $showLoadingIndicator)
                            .padding(.horizontal, 20)
                            .offset(y: -60)

                        OfferZoneView()
                            .padding(.horizontal, 20)
                            .padding(.top, -40)

                        AddBoardingPassButton()
                            .padding(.horizontal, 20)
                            .padding(.top, 16)
                            .padding(.bottom, 20)
                    }
                }

                if showLoadingIndicator {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                    ActivityIndicatorView(isVisible: $showLoadingIndicator, type: .default())
                        .frame(width: 40, height: 40)
                        .foregroundColor(.flightlyPrimary)
                }
            }
            .navigationBarHidden(true)
        }
    }
}

// MARK: - Color Extensions
extension Color {
    static let flightlyPrimary = Color(red: 0/255, green: 133/255, blue: 255/255)
    static let flightlyBackground = Color(red: 242/255, green: 242/255, blue: 247/255)
    static let flightlyBorder = Color(red: 239/255, green: 239/255, blue: 239/255)
    static let flightlyLabelText = Color(red: 115/255, green: 115/255, blue: 115/255)
    static let flightlyValueText = Color(red: 6/255, green: 16/255, blue: 26/255)
}

// MARK: - Header Section
struct HeaderSection: View {
    @ObservedObject var viewModel: FlightSearchViewModel

    var body: some View {
        ZStack(alignment: .top) {
            Color.flightlyPrimary
                .frame(height: 301)

            VStack(spacing: 16) {
                HeaderView()
                    .padding(.horizontal, 20)
                    .padding(.top, 50)

                TripTypeSelector(selectedTripType: $viewModel.selectedTripType)
                    .padding(.horizontal, 20)
            }
        }
    }
}

// MARK: - Header View
struct HeaderView: View {
    var body: some View {
        HStack {
            Image("ProfileImage")
                .resizable()
                .frame(width: 36, height: 36)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(Color.white, lineWidth: 1)
                )

            Spacer()

            Button(action: {}) {
                Image("NotificationIcon")
                    .resizable()
                    .renderingMode(.template)
                    .foregroundColor(.white)
                    .frame(width: 24, height: 24)
            }
        }
    }
}

// MARK: - Trip Type Selector
struct TripTypeSelector: View {
    @Binding var selectedTripType: FlightSearchViewModel.TripType

    var body: some View {
        HStack(spacing: 2) {
            Button(action: {
                selectedTripType = .oneWay
            }) {
                Text("One Way")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(selectedTripType == .oneWay ? .flightlyPrimary : .flightlyValueText)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(selectedTripType == .oneWay ? Color.white : Color.clear)
                    .cornerRadius(90)
            }

            Button(action: {
                selectedTripType = .roundTrip
            }) {
                Text("Round Trip")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(selectedTripType == .roundTrip ? .flightlyPrimary : .flightlyValueText)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(selectedTripType == .roundTrip ? Color.white : Color.clear)
                    .cornerRadius(90)
            }
        }
        .padding(2)
        .background(Color.white)
        .cornerRadius(90)
    }
}

// MARK: - Search Card View
struct SearchCardView: View {
    @ObservedObject var viewModel: FlightSearchViewModel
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
        VStack(spacing: 12) {
            ZStack(alignment: .trailing) {
                VStack(spacing: 12) {
                    StationFieldView(
                        icon: "DepartureIcon",
                        label: "From",
                        value: viewModel.origin?.name ?? "Mumbai",
                        stationType: .origin,
                        stationRepository: stationRepository,
                        onSelect: { station in
                            viewModel.origin = station
                        }
                    )

                    StationFieldView(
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
                    Image("SwapIcon")
                        .resizable()
                        .frame(width: 40, height: 40)
                }
                .offset(x: 8)
            }
            .padding(.trailing, 32)

            HStack(spacing: 12) {
                DateFieldView(
                    label: "Departure",
                    value: viewModel.departureDate.toShortString,
                    borderColor: .flightlyBorder,
                    date: $viewModel.departureDate
                )

                ReturnDateFieldView(
                    showReturnDate: viewModel.selectedTripType == .roundTrip,
                    borderColor: .flightlyPrimary
                )
            }

            PassengerFieldView(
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

            Button(action: {
                searchFlights()
            }) {
                Text("Search Flight")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.flightlyPrimary)
                    .cornerRadius(10)
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
        .sheet(isPresented: $isPresented) {
            FlightsListView(flights: viewModel.flights, isPresented: $isPresented)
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
                isPresented = true
                showLoadingIndicator = false
            } catch {
                showLoadingIndicator = false
                isErrorPresented = true
            }
        }
    }
}

// MARK: - Station Field View
struct StationFieldView: View {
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
                        .font(.system(size: 12))
                        .foregroundColor(.flightlyLabelText)
                    Text(value)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.flightlyValueText)
                }

                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.flightlyBorder, lineWidth: 1)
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

// MARK: - Date Field View
struct DateFieldView: View {
    let label: String
    let value: String
    let borderColor: Color
    @Binding var date: Date
    @State private var isPresented: Bool = false

    var body: some View {
        Button(action: {
            isPresented = true
        }) {
            HStack(spacing: 12) {
                Image("ArrivalIcon")
                    .resizable()
                    .frame(width: 24, height: 24)

                VStack(alignment: .leading, spacing: 2) {
                    Text(label)
                        .font(.system(size: 12))
                        .foregroundColor(.flightlyLabelText)
                    Text(value)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.flightlyValueText)
                }

                Spacer()
            }
            .padding(.horizontal, 16)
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

// MARK: - Return Date Field View
struct ReturnDateFieldView: View {
    let showReturnDate: Bool
    let borderColor: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Add")
                .font(.system(size: 12))
                .foregroundColor(.flightlyLabelText)
            Text("Return Date")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.flightlyValueText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white)
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(borderColor, lineWidth: 1)
        )
    }
}

// MARK: - Passenger Field View
struct PassengerFieldView: View {
    let passengerCount: PassengerCount
    let onUpdate: (PassengerCount) -> Void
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
                        .font(.system(size: 12))
                        .foregroundColor(.flightlyLabelText)
                    Text(passengerText())
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.flightlyValueText)
                }

                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.flightlyBorder, lineWidth: 1)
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
                        .foregroundColor(.flightlyPrimary)
                }
                .padding()
            }

            DatePicker("Select Departure Date", selection: $selectedDate, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .tint(.flightlyPrimary)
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
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.flightlyValueText)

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
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.flightlyPrimary)

                Spacer()

                Image("PlusIcon")
                    .resizable()
                    .renderingMode(.template)
                    .foregroundColor(.flightlyPrimary)
                    .frame(width: 24, height: 24)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(Color.white)
            .cornerRadius(70)
            .overlay(
                RoundedRectangle(cornerRadius: 70)
                    .stroke(Color.flightlyPrimary, lineWidth: 1)
            )
        }
    }
}

// MARK: - Date Extension
extension Date {
    var toShortString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM dd, yyyy"
        return formatter.string(from: self)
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
