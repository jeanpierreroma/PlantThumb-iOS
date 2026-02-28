//
//  VegetableDetailView.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import SwiftUI

struct VegetableDetailView: View {
    @State private var viewModel: VegetableDetailViewModel

    init(vegetableID: UUID, viewModel: VegetableDetailViewModel? = nil) {
        let resolvedViewModel = viewModel ?? VegetableDetailViewModel(
            vegetableID: vegetableID,
            client: VegetableClient(baseURL: AppConfiguration.apiBaseURL)
        )
        _viewModel = State(initialValue: resolvedViewModel)
    }

    var body: some View {
        Group {
            if viewModel.isLoading && viewModel.vegetable == nil {
                ProgressView("Loading details...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let vegetable = viewModel.vegetable {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        hero(vegetable)
                        summary(vegetable)
                        textSection("Description", vegetable.description)
                        textSection("Sowing", vegetable.sowingDescription ?? vegetable.sowIndoors)
                        textSection("Growing", vegetable.growingDescription)
                        textSection("Harvest", vegetable.harvestDescription)
                        textSection("Health Benefits", vegetable.healthBenefits)
                    }
                    .padding(16)
                }
                .background(
                    LinearGradient(
                        colors: [
                            Color(red: 0.96, green: 0.98, blue: 0.94),
                            Color(red: 0.99, green: 0.96, blue: 0.92)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .ignoresSafeArea()
                )
            } else {
                ContentUnavailableView(
                    "Vegetable Unavailable",
                    systemImage: "exclamationmark.triangle",
                    description: Text(viewModel.errorMessage ?? "Unable to load the vegetable details.")
                )
            }
        }
        .navigationTitle(viewModel.vegetable?.name ?? "Details")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadIfNeeded()
        }
    }

    private func hero(_ vegetable: Vegetable) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            AsyncImage(url: URL(string: vegetable.thumbnailImage)) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                default:
                    LinearGradient(
                        colors: [Color.green.opacity(0.35), Color.orange.opacity(0.25)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 240)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))

            VStack(alignment: .leading, spacing: 8) {
                Text(vegetable.name)
                    .font(.largeTitle.bold())

                Text("Code \(vegetable.vegetableCode) • Catalog \(vegetable.catalogId)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                HStack(spacing: 8) {
                    detailChip(vegetable.season)
                    detailChip("\(vegetable.pests.count) pests")
                    detailChip("\(vegetable.daysToGermination)d germination")
                }
            }
        }
    }

    private func summary(_ vegetable: Vegetable) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Growing Snapshot")
                .font(.headline)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                summaryTile("Harvest Seeds", "\(vegetable.daysToHarvestSeeds) days")
                summaryTile("Harvest Seedlings", "\(vegetable.daysToHarvestSeedlings) days")
                summaryTile("Soil Temp", vegetable.germinationSoilTemp)
                summaryTile("Light", vegetable.light)
                summaryTile("Watering", vegetable.watering)
                summaryTile("pH Range", vegetable.phRange)
            }
        }
        .padding(18)
        .background(Color.white.opacity(0.84), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func textSection(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)

            Text(text)
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .padding(18)
        .background(Color.white.opacity(0.84), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func summaryTile(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title.uppercased())
                .font(.caption2.weight(.bold))
                .foregroundStyle(.secondary)

            Text(value)
                .font(.subheadline.weight(.semibold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(red: 0.94, green: 0.97, blue: 0.93), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func detailChip(_ value: String) -> some View {
        Text(value)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.white.opacity(0.84), in: Capsule())
    }
}
