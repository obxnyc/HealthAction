import SwiftUI

/// The add-food hub: pick from the saved library, search Open Food Facts (with
/// optional barcode scan), or enter a custom food by hand.
struct AddFoodView: View {
    enum Mode: String, CaseIterable, Identifiable {
        case library = "Library"
        case search = "Search"
        case custom = "Custom"
        var id: String { rawValue }
    }

    @Environment(\.dismiss) private var dismiss
    @State private var mode: Mode = .library

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Mode", selection: $mode) {
                    ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding(16)

                switch mode {
                case .library: LibraryList()
                case .search: SearchList()
                case .custom: CustomFoodForm()
                }
            }
            .background(Theme.ironBlack.ignoresSafeArea())
            .navigationTitle("Add Food")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }.tint(Theme.gold)
                }
            }
        }
    }
}

// MARK: - Saved library

private struct LibraryList: View {
    @Environment(AppStore.self) private var store
    @State private var query = ""
    @State private var selected: SavedFood?

    private var filtered: [SavedFood] {
        guard !query.isEmpty else { return store.savedFoods }
        return store.savedFoods.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        List {
            ForEach(filtered) { food in
                Button { selected = food } label: { SavedFoodRow(food: food) }
                    .listRowBackground(Theme.surface)
            }
            .onDelete { idx in
                idx.map { filtered[$0] }.forEach(store.deleteSavedFood)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .searchable(text: $query, prompt: "Filter your foods")
        .overlay {
            if store.savedFoods.isEmpty {
                ContentUnavailableView("No saved foods", systemImage: "tray",
                                       description: Text("Add foods from Search or Custom to build your library."))
            }
        }
        .sheet(item: $selected) { food in
            ConfigureAndLogSheet(draft: FoodDraft(from: food), alreadySaved: true)
        }
    }
}

private struct SavedFoodRow: View {
    var food: SavedFood
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(food.name).font(.subheadline.weight(.semibold)).foregroundStyle(Theme.chalk)
                Text("\(food.servingLabel) · P \(Int(food.protein))  C \(Int(food.carbs))  F \(Int(food.fat))")
                    .font(.caption.monospacedDigit()).foregroundStyle(Theme.chalkDim)
            }
            Spacer()
            Text("\(Int(food.calories)) cal").font(.subheadline.monospacedDigit()).foregroundStyle(Theme.gold)
            Image(systemName: "plus.circle.fill").foregroundStyle(Theme.gold)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Database search

private struct SearchList: View {
    @State private var query = ""
    @State private var results: [FoodHit] = []
    @State private var loading = false
    @State private var errorText: String?
    @State private var showScanner = false
    @State private var selected: FoodHit?

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "magnifyingglass").foregroundStyle(Theme.chalkDim)
                TextField("Search foods (Open Food Facts)", text: $query)
                    .foregroundStyle(Theme.chalk)
                    .submitLabel(.search)
                    .onSubmit { Task { await run() } }
                Button { showScanner = true } label: {
                    Image(systemName: "barcode.viewfinder").font(.title3).foregroundStyle(Theme.gold)
                }
            }
            .padding(12)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .padding(.horizontal, 16)

            if loading {
                Spacer(); ProgressView().tint(Theme.gold); Spacer()
            } else if let errorText {
                Spacer()
                ContentUnavailableView("No results", systemImage: "exclamationmark.magnifyingglass",
                                       description: Text(errorText))
                Spacer()
            } else {
                List(results) { hit in
                    Button { selected = hit } label: { HitRow(hit: hit) }
                        .listRowBackground(Theme.surface)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .overlay {
                    if results.isEmpty && !query.isEmpty {
                        ContentUnavailableView("Search to begin", systemImage: "magnifyingglass")
                    }
                }
            }
        }
        .padding(.top, 4)
        .sheet(isPresented: $showScanner) {
            BarcodeScannerView { code in
                showScanner = false
                Task { await lookup(barcode: code) }
            }
        }
        .sheet(item: $selected) { hit in
            ConfigureAndLogSheet(draft: FoodDraft(from: hit), alreadySaved: false)
        }
    }

    private func run() async {
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        loading = true; errorText = nil
        do {
            results = try await FoodDatabase.search(query)
            if results.isEmpty { errorText = "Nothing found for “\(query)”." }
        } catch {
            errorText = "Couldn't reach the food database. Check your connection."
        }
        loading = false
    }

    private func lookup(barcode: String) async {
        loading = true; errorText = nil
        do {
            let hit = try await FoodDatabase.product(barcode: barcode)
            selected = hit
        } catch {
            errorText = "No product found for barcode \(barcode)."
        }
        loading = false
    }
}

private struct HitRow: View {
    var hit: FoodHit
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(hit.displayName).font(.subheadline.weight(.semibold)).foregroundStyle(Theme.chalk).lineLimit(2)
                Text("\(hit.servingLabel) · P \(Int(hit.protein))  C \(Int(hit.carbs))  F \(Int(hit.fat))")
                    .font(.caption.monospacedDigit()).foregroundStyle(Theme.chalkDim)
            }
            Spacer()
            Text("\(Int(hit.calories)) cal").font(.subheadline.monospacedDigit()).foregroundStyle(Theme.gold)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Custom entry

private struct CustomFoodForm: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var draft = FoodDraft()
    @State private var saveToLibrary = true

    var body: some View {
        Form {
            Section("Food") {
                TextField("Name", text: $draft.name)
                TextField("Serving label (e.g. 1 cup)", text: $draft.servingLabel)
            }
            Section("Per serving") {
                MacroField(label: "Calories", value: $draft.calories, unit: "cal")
                MacroField(label: "Protein", value: $draft.protein, unit: "g")
                MacroField(label: "Carbs", value: $draft.carbs, unit: "g")
                MacroField(label: "Fat", value: $draft.fat, unit: "g")
            }
            Section {
                Stepper(value: $draft.servings, in: 0.5...20, step: 0.5) {
                    Text("Servings: \(draft.servings, specifier: "%.1f")")
                }
                Toggle("Save to my library", isOn: $saveToLibrary)
            }
            Section {
                Button {
                    if saveToLibrary { store.addSavedFood(draft.savedFood) }
                    store.mutateToday { $0.foods.append(draft.loggedFood) }
                    dismiss()
                } label: {
                    Text("Add to today").frame(maxWidth: .infinity)
                }
                .disabled(draft.name.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .scrollContentBackground(.hidden)
        .tint(Theme.gold)
    }
}

private struct MacroField: View {
    var label: String
    @Binding var value: Double
    var unit: String
    var body: some View {
        HStack {
            Text(label)
            Spacer()
            TextField("0", value: $value, format: .number)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: 90)
            Text(unit).foregroundStyle(Theme.chalkDim)
        }
    }
}
