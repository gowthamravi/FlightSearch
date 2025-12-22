//
//  StationListView.swift
//  FlightSearch
//
//  Created by Gowtham on 04/11/2023.
//

import SwiftUI

struct StationListView: View {
    @StateObject private var viewModel: StationSelectionViewModel
    @Binding var isPresented: Bool
    let stationType: StationType
    let onSelect: (Station) -> Void

    init(
        stationRepository: StationRepositoryProtocol,
        isPresented: Binding<Bool>,
        stationType: StationType,
        onSelect: @escaping (Station) -> Void
    ) {
        _viewModel = StateObject(wrappedValue: StationSelectionViewModel(stationRepository: stationRepository))
        _isPresented = isPresented
        self.stationType = stationType
        self.onSelect = onSelect
    }

    var body: some View {
        NavigationStack {
            ZStack {
                List(viewModel.filteredStations) { station in
                    Button {
                        onSelect(station)
                        isPresented = false
                    } label: {
                        StationRowItem(station: station)
                    }
                    .buttonStyle(.plain)
                }
                .navigationTitle(stationType == .origin ? "Choose Departure" : "Choose Destination")
                .navigationBarTitleDisplayMode(.large)
                .searchable(text: $viewModel.searchQuery, prompt: "Search by name, code, or country")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Cancel") {
                            isPresented = false
                        }
                    }
                }

                if viewModel.isLoading {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                    ProgressView("Loading stations...")
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(10)
                        .shadow(radius: 10)
                }
            }
        }
        .task {
            await viewModel.loadAllStations()
        }
    }
}

struct StationRowItem: View {
    let station: Station

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(station.name)
                .font(.headline)
            HStack {
                Text(station.code)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Text("•")
                    .foregroundColor(.secondary)
                Text(station.country)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
    }
}
