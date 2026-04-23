import SwiftUI

struct AddRecordView: View {
    @Environment(AppViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss

    let defaultCategory: SportCategory
    let initialName: String?

    @State private var category: SportCategory
    @State private var name: String
    @State private var valueText: String = ""
    @State private var unit: String

    private var canSave: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty && Double(valueText) != nil }

    init(defaultCategory: SportCategory = .lifting, initialName: String? = nil) {
        self.defaultCategory = defaultCategory
        self.initialName = initialName
        _category = State(initialValue: defaultCategory)
        _name = State(initialValue: initialName ?? "")
        _unit = State(initialValue: defaultCategory.defaultUnit)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Category") {
                    categoryGrid
                        .listRowInsets(.init())
                        .listRowBackground(Color.clear)
                }

                Section("Details") {
                    TextField("Exercise name (e.g. Squat)", text: $name)
                        .autocorrectionDisabled()

                    HStack {
                        TextField("Value", text: $valueText)
                            .keyboardType(.decimalPad)

                        Divider()

                        Picker("Unit", selection: $unit) {
                            ForEach(category.units, id: \.self) { u in
                                Text(u).tag(u)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(.prAccent)
                        .frame(maxWidth: 120)
                    }
                }
            }
            .navigationTitle(initialName != nil ? "Update PR" : "New PR")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .bold()
                        .disabled(!canSave)
                        .tint(.prAccent)
                }
            }
            .onChange(of: category) { _, newCat in
                unit = newCat.defaultUnit
            }
        }
    }

    // MARK: - Category grid

    private let gridColumns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)

    private var categoryGrid: some View {
        LazyVGrid(columns: gridColumns, spacing: 10) {
            ForEach(SportCategory.allCases) { cat in
                let selected = category == cat
                VStack(spacing: 6) {
                    Image(systemName: cat.icon)
                        .font(.title3)
                        .foregroundStyle(selected ? .white : .prAccent)
                    Text(cat.displayName)
                        .font(.caption)
                        .foregroundStyle(selected ? .white : .primary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(selected ? Color.prAccent : Color.clear)
                .glassCard()
                .animation(.easeInOut(duration: 0.15), value: selected)
                .onTapGesture { category = cat }
            }
        }
        .padding(12)
    }

    // MARK: - Save

    private func save() {
        guard let doubleValue = Double(valueText), !name.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        let record = PersonalRecord(
            category: category,
            name: name.trimmingCharacters(in: .whitespaces),
            value: doubleValue,
            unit: unit
        )
        viewModel.addRecord(record)
        dismiss()
    }
}
