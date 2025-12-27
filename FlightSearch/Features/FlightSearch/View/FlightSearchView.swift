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
    @State private var isFlightsPresented: Bool = false
    @State private var isErrorPresented: Bool = false

    private let primaryBlue = Color(red: 0, green: 0.52, blue: 1.0)
    private let backgroundColor = Color(red: 0.95, green: 0.95, blue: 0.97)
    private let labelGray = Color(red: 0.45, green: 0.45, blue: 0.45)
    private let textDark = Color(red: 0.02, green: 0.06, blue: 0.10)

    init(viewModel: FlightSearchViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        ZStack {
            backgroundColor.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 0) {
                    headerSection
                    searchSection
                    offerSection
                }
            }

            if showLoadingIndicator {
                Color.black.opacity(0.3).ignoresSafeArea()
                ActivityIndicatorView(isVisible: $showLoadingIndicator, type: .default())
                    .frame(width: 50, height: 50)
                    .foregroundColor(primaryBlue)
            }
        }
        .sheet(isPresented: $isFlightsPresented) {
            FlightsListView(flights: viewModel.flights, isPresented: $isFlightsPresented)
        }
        .sheet(isPresented: $isErrorPresented) {
            ContentUnAvailableCustomView(isPresented: $isErrorPresented)
        }
    }

    private var headerSection: some View {
        ZStack(alignment: .top) {
            primaryBlue
                .frame(height: 280)

            VStack(spacing: 0) {
                HStack {
                    Image("ProfileImage")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 36, height: 36)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.white, lineWidth: 1))

                    Spacer()

                    ZStack(alignment: .topTrailing) {
                        Image("NotificationIcon")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 24, height: 24)

                        Circle()
                            .fill(Color.red)
                            .frame(width: 8, height: 8)
                            .offset(x: 2, y: -2)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 60)

                TripTypeSelectorView(selectedTripType: $viewModel.selectedTripType)
                    .padding(.horizontal, 20)
                    .padding(.top, 24)
            }
        }
    }

    private var searchSection: some View {
        VStack(spacing: 0) {
            SearchCardView(
                viewModel: viewModel,
                showLoadingIndicator: $showLoadingIndicator,
                isFlightsPresented: $isFlightsPresented,
                isErrorPresented: $isErrorPresented,
                primaryBlue: primaryBlue,
                labelGray: labelGray,
                textDark: textDark
            )
            .padding(.horizontal, 20)
            .offset(y: -120)
        }
    }

    private var offerSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Offer Zone")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(textDark)

            Image("OfferBanner")
                .resizable()
                .scaledToFill()
                .frame(height: 134)
                .clipShape(RoundedRectangle(cornerRadius: 12))

            AddBoardingPassButton(primaryBlue: primaryBlue)
        }
        .padding(.horizontal, 20)
        .offset(y: -100)
    }
}

struct TripTypeSelectorView: View {
    @Binding var selectedTripType: FlightSearchViewModel.TripType

    var body: some View {
        HStack(spacing: 0) {
            Button(action: { selectedTripType = .oneWay }) {
                Text("One Way")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(selectedTripType == .oneWay ? Color(red: 0, green: 0.52, blue: 1.0) : .white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(selectedTripType == .oneWay ? Color.white : Color.clear)
                    .cornerRadius(90, corners: [.topLeft, .bottomLeft])
            }

            Button(action: { selectedTripType = .roundTrip }) {
                Text("Round Trip")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(selectedTripType == .roundTrip ? Color(red: 0, green: 0.52, blue: 1.0) : .white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(selectedTripType == .roundTrip ? Color.white : Color.clear)
                    .cornerRadius(90, corners: [.topRight, .bottomRight])
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 90)
                .stroke(Color.white, lineWidth: 1)
        )
    }
}

struct SearchCardView: View {
    @ObservedObject var viewModel: FlightSearchViewModel
    @Binding var showLoadingIndicator: Bool
    @Binding var isFlightsPresented: Bool
    @Binding var isErrorPresented: Bool

    let primaryBlue: Color
    let labelGray: Color
    let textDark: Color

    private let stationRepository: StationRepositoryProtocol = StationRepository()
    private let borderGray = Color(red: 0.94, green: 0.94, blue: 0.94)

    var body: some View {
        VStack(spacing: 12) {
            ZStack(alignment: .trailing) {
                VStack(spacing: 12) {
                    LocationFieldView(
                        icon: "DepartureIcon",
                        label: "From",
                        value: viewModel.origin?.name ?? "Mumbai",
                        labelColor: labelGray,
                        textColor: textDark,
                        borderColor: borderGray,
                        stationType: .origin,
                        stationRepository: stationRepository,
                        onSelect: { viewModel.origin = $0 }
                    )

                    LocationFieldView(
                        icon: "ArrivalIcon",
                        label: "To",
                        value: viewModel.destination?.name ?? "Sydney",
                        labelColor: labelGray,
                        textColor: textDark,
                        borderColor: borderGray,
                        stationType: .destination,
                        stationRepository: stationRepository,
                        onSelect: { viewModel.destination = $0 }
                    )
                }

                Button(action: { viewModel.swapStations() }) {
                    ZStack {
                        Circle()
                            .fill(primaryBlue)
                            .frame(width: 40, height: 40)

                        Image("SwapIcon")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 16, height: 16)
                    }
                }
                .padding(.trailing, 8)
            }

            HStack(spacing: 12) {
                DateFieldView(
                    label: "Departure",
                    value: viewModel.departureDate.toString,
                    labelColor: labelGray,
                    textColor: textDark,
                    borderColor: borderGray,
                    date: $viewModel.departureDate
                )

                if viewModel.selectedTripType == .roundTrip {
                    DateFieldView(
                        label: "Return Date",
                        value: "Add",
                        labelColor: labelGray,
                        textColor: textDark,
                        borderColor: primaryBlue,
                        date: .constant(Date()),
                        hasBlueBorder: true
                    )
                }
            }

            TravellersFieldView(
                passengerCount: viewModel.passengers,
                labelColor: labelGray,
                textColor: textDark,
                borderColor: borderGray,
                onUpdate: { viewModel.updatePassengers(adults: $0.adults, teens: $0.teens, children: $0.children, infants: $0.infants) }
            )

            Button(action: { searchFlights() }) {
                Text("Search Flight")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(primaryBlue)
                    .cornerRadius(10)
            }
            .padding(.top, 8)
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 4)
    }

    private func searchFlights() {
        Task {
            do {
                showLoadingIndicator = true
                try await viewModel.searchFlights()
                showLoadingIndicator = false
                isFlightsPresented = true
            } catch {
                showLoadingIndicator = false
                isErrorPresented = true
            }
        }
    }
}

struct LocationFieldView: View {
    let icon: String
    let label: String
    let value: String
    let labelColor: Color
    let textColor: Color
    let borderColor: Color
    let stationType: StationType
    let stationRepository: StationRepositoryProtocol
    let onSelect: (Station) -> Void

    @State private var isPresented = false

    var body: some View {
        Button(action: { isPresented = true }) {
            HStack(spacing: 12) {
                Image(icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)

                VStack(alignment: .leading, spacing: 2) {
                    Text(label)
                        .font(.system(size: 12))
                        .foregroundColor(labelColor)

                    Text(value)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(textColor)
                }

                Spacer()
            }
            .padding(14)
            .background(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(borderColor, lineWidth: 1)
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

struct DateFieldView: View {
    let label: String
    let value: String
    let labelColor: Color
    let textColor: Color
    let borderColor: Color
    @Binding var date: Date
    var hasBlueBorder: Bool = false

    @State private var isPresented = false

    var body: some View {
        Button(action: { isPresented = true }) {
            HStack(spacing: 8) {
                Image(systemName: "calendar")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .foregroundColor(hasBlueBorder ? borderColor : labelColor)

                VStack(alignment: .leading, spacing: 2) {
                    Text(label)
                        .font(.system(size: 12))
                        .foregroundColor(hasBlueBorder ? borderColor : labelColor)

                    Text(value)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(textColor)
                }

                Spacer()
            }
            .padding(12)
            .background(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(borderColor, lineWidth: 1)
            )
        }
        .sheet(isPresented: $isPresented) {
            SelectDateView(selectedDate: $date, isPresented: $isPresented)
        }
    }
}

struct TravellersFieldView: View {
    let passengerCount: PassengerCount
    let labelColor: Color
    let textColor: Color
    let borderColor: Color
    let onUpdate: (PassengerCount) -> Void

    @State private var isPresented = false

    var body: some View {
        Button(action: { isPresented = true }) {
            HStack(spacing: 12) {
                Image("TravellersIcon")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Travellers")
                        .font(.system(size: 12))
                        .foregroundColor(labelColor)

                    Text(passengerText)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(textColor)
                }

                Spacer()
            }
            .padding(14)
            .background(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(borderColor, lineWidth: 1)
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

    private var passengerText: String {
        if passengerCount.total == 1 && passengerCount.adults == 1 {
            return "1 Adult"
        }
        return "\(passengerCount.total) Passengers"
    }
}

struct AddBoardingPassButton: View {
    let primaryBlue: Color

    var body: some View {
        Button(action: {}) {
            HStack {
                Text("Add boarding Pass")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(primaryBlue)

                Spacer()

                Image("AddIcon")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
            }
            .padding(16)
            .background(Color.white)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(primaryBlue, lineWidth: 1)
            )
        }
    }
}

struct SelectDateView: View {
    @Binding var selectedDate: Date
    @Binding var isPresented: Bool

    var body: some View {
        VStack {
            HStack {
                Spacer()
                Button { isPresented.toggle() } label: {
                    Text("Done")
                }
                .padding()
            }

            DatePicker("Select Date", selection: $selectedDate, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .padding()

            Spacer()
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
