//
//  VegetableListView.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import SwiftUI

struct VegetableListView: View {
    @State private var viewModel: VegetableListViewModel

    init(viewModel: VegetableListViewModel? = nil) {
        let resolvedViewModel = viewModel ?? VegetableListViewModel(
            client: VegetableClient(baseURL: AppConfiguration.apiBaseURL)
        )
        _viewModel = State(initialValue: resolvedViewModel)
    }

    var body: some View {
        let filterTextBinding = Binding(
            get: { viewModel.filterText },
            set: { viewModel.filterText = $0 }
        )
        let filterFieldBinding = Binding(
            get: { viewModel.filterField },
            set: { viewModel.filterField = $0 }
        )
        let sortFieldBinding = Binding(
            get: { viewModel.sortField },
            set: { viewModel.sortField = $0 }
        )
        let pageSizeBinding = Binding(
            get: { viewModel.pageSize },
            set: { viewModel.pageSize = $0 }
        )
        let pageBinding = Binding(
            get: { viewModel.page },
            set: { viewModel.page = $0 }
        )

        ScrollView {
            VStack(spacing: 20) {
                controlsCard(
                    filterText: filterTextBinding,
                    filterField: filterFieldBinding,
                    sortField: sortFieldBinding,
                    pageSize: pageSizeBinding,
                    page: pageBinding
                )
                paginationCard
                content
            }
            .padding(16)
        }
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.95, green: 0.98, blue: 0.93),
                    Color(red: 0.99, green: 0.97, blue: 0.93)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        )
        .navigationTitle("Vegetables")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Task { await viewModel.load() }
                } label: {
                    if viewModel.isLoading {
                        ProgressView()
                    } else {
                        Image(systemName: "arrow.clockwise")
                    }
                }
                .disabled(viewModel.isLoading)
            }
        }
        .task {
            await viewModel.loadIfNeeded()
        }
        .refreshable {
            await viewModel.load()
        }
        .alert("Request Failed", isPresented: errorBinding) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    private func controlsCard(
        filterText: Binding<String>,
        filterField: Binding<VegetableFilterField>,
        sortField: Binding<VegetableSortField>,
        pageSize: Binding<Int>,
        page: Binding<Int>
    ) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Query")
                .font(.headline)

            TextField(viewModel.filterField.prompt, text: filterText)
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .onSubmit {
                    Task { await viewModel.applyQuery() }
                }

            HStack {
                Menu {
                    Picker("Filter Field", selection: filterField) {
                        ForEach(VegetableFilterField.allCases) { field in
                            Text(field.title).tag(field)
                        }
                    }
                } label: {
                    filterChip(title: "Field", value: viewModel.filterField.title)
                }

                Menu {
                    Picker("Sort", selection: sortField) {
                        ForEach(VegetableSortField.allCases, id: \.self) { field in
                            Text(field.title).tag(field)
                        }
                    }
                } label: {
                    filterChip(title: "Sort", value: viewModel.sortField.title)
                }
            }

            HStack {
                Menu {
                    Picker("Page Size", selection: pageSize) {
                        ForEach([10, 20, 50, 100], id: \.self) { value in
                            Text("\(value)").tag(value)
                        }
                    }
                } label: {
                    filterChip(title: "Page Size", value: "\(viewModel.pageSize)")
                }

                Button {
                    viewModel.sortDirection = viewModel.sortDirection == .ascending ? .descending : .ascending
                } label: {
                    filterChip(
                        title: "Order",
                        value: viewModel.sortDirection == .ascending ? "Ascending" : "Descending"
                    )
                }
                .buttonStyle(.plain)
            }

            Stepper(value: page, in: 1...999) {
                Text("Page \(viewModel.page)")
                    .font(.subheadline)
            }

            HStack {
                Button("Reset") {
                    Task { await viewModel.resetQuery() }
                }
                .buttonStyle(.bordered)

                Button("Apply") {
                    Task { await viewModel.applyQuery() }
                }
                .buttonStyle(.borderedProminent)
                .tint(Color(red: 0.23, green: 0.48, blue: 0.24))
            }
        }
        .padding(18)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var paginationCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(viewModel.paginationSummary)
                .font(.subheadline.weight(.semibold))

            HStack {
                Button {
                    Task { await viewModel.loadPreviousPage() }
                } label: {
                    Label("Previous", systemImage: "chevron.left")
                }
                .buttonStyle(.bordered)
                .disabled(!viewModel.canLoadPreviousPage || viewModel.isLoading)

                Button {
                    Task { await viewModel.loadNextPage() }
                } label: {
                    Label("Next", systemImage: "chevron.right")
                }
                .buttonStyle(.bordered)
                .disabled(!viewModel.canLoadNextPage || viewModel.isLoading)

                Spacer()

                if let selfLink = viewModel.selfLink() {
                    Link(destination: selfLink) {
                        Label("Self", systemImage: "link")
                    }
                    .font(.caption.weight(.semibold))
                }
            }
        }
        .padding(18)
        .background(Color.white.opacity(0.82), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading && viewModel.vegetables.isEmpty {
            ProgressView("Loading vegetables...")
                .frame(maxWidth: .infinity, minHeight: 240)
        } else if viewModel.visibleVegetables.isEmpty {
            ContentUnavailableView(
                "No Vegetables Found",
                systemImage: "leaf",
                description: Text("Try another filter or move to a different page.")
            )
            .frame(maxWidth: .infinity, minHeight: 240)
        } else {
            LazyVStack(spacing: 14) {
                ForEach(viewModel.visibleVegetables) { vegetable in
                    NavigationLink {
                        VegetableDetailView(vegetableID: vegetable.id)
                    } label: {
                        VegetableRowCard(vegetable: vegetable)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func filterChip(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title.uppercased())
                .font(.caption2.weight(.bold))
                .foregroundStyle(.secondary)

            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color.white.opacity(0.82), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    viewModel.dismissError()
                }
            }
        )
    }
}

private struct VegetableRowCard: View {
    let vegetable: VegetableListItem

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            AsyncImage(url: vegetable.thumbnailImage) { phase in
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
                    .overlay(
                        Image(systemName: "leaf.fill")
                            .font(.title2)
                            .foregroundStyle(.white.opacity(0.9))
                    )
                }
            }
            .frame(width: 84, height: 84)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(vegetable.name)
                            .font(.headline)
                            .foregroundStyle(.primary)

                        Text("Code \(vegetable.vegetableCode)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Spacer(minLength: 12)

                    Text("\(vegetable.pestCount) pests")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.black.opacity(0.06), in: Capsule())
                }

                Text(vegetable.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(3)

                HStack(spacing: 8) {
                    statBadge("\(vegetable.daysToGermination)d")
                    statBadge(vegetable.season)
                    statBadge("Catalog \(vegetable.catalogId)")
                }
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.88), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: Color.black.opacity(0.05), radius: 18, y: 10)
    }

    private func statBadge(_ value: String) -> some View {
        Text(value)
            .font(.caption.weight(.semibold))
            .foregroundStyle(Color(red: 0.22, green: 0.39, blue: 0.22))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color(red: 0.92, green: 0.97, blue: 0.91), in: Capsule())
    }
}
