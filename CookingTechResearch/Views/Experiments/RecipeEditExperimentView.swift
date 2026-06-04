import SwiftUI

// MARK: - Models

struct RecipeSubStep: Identifiable, Hashable {
    let id = UUID()
    var text: String
}

struct RecipeStep: Identifiable, Hashable {
    let id = UUID()
    var text: String
    var imageName: String? // Simulated photo filename or state
    var subSteps: [RecipeSubStep] = []
    var isExpanded: Bool = true
}

// MARK: - Sub-Step Views

struct RecipeSubStepRow: View {
    @Binding var subStep: RecipeSubStep
    var onDelete: () -> Void
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Button(action: {
                withAnimation {
                    onDelete()
                }
            }) {
                Image(systemName: "minus.circle.fill")
                    .foregroundColor(.red)
                    .font(.title3)
            }
            .buttonStyle(.plain)
            .padding(.top, 1)
            
            TextField("Breakdown instruction...", text: $subStep.text, axis: .vertical)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

struct RecipeSubStepListView: View {
    @Binding var subSteps: [RecipeSubStep]
    
    var body: some View {
        ForEach($subSteps) { $subStep in
            RecipeSubStepRow(
                subStep: $subStep,
                onDelete: {
                    if let idx = subSteps.firstIndex(where: { $0.id == subStep.id }) {
                        subSteps.remove(at: idx)
                    }
                }
            )
        }
        .onDelete { offsets in
            subSteps.remove(atOffsets: offsets)
        }
        .onMove { source, destination in
            subSteps.move(fromOffsets: source, toOffset: destination)
        }
    }
}

// MARK: - Main Step Views

struct RecipeStepHeaderView: View {
    let index: Int
    @Binding var step: RecipeStep
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Step number badge
            ZStack {
                Circle()
                    .fill(Color.accentColor.opacity(0.15))
                    .frame(width: 24, height: 24)
                Text("\(index + 1)")
                    .font(.caption2.bold())
                    .foregroundColor(.accentColor)
            }
            .padding(.top, 4)
            
            VStack(alignment: .leading, spacing: 8) {
                TextField("Main step instruction...", text: $step.text, axis: .vertical)
                    .font(.body)
                    .lineLimit(1...5)
                
                HStack(spacing: 12) {
                    if step.imageName != nil {
                        simulatedSmallThumbnail
                        
                        Button(role: .destructive, action: {
                            withAnimation {
                                step.imageName = nil
                            }
                        }) {
                            Label("Remove", systemImage: "trash")
                                .font(.caption2.bold())
                        }
                        .buttonStyle(.bordered)
                        .tint(.red)
                        .controlSize(.mini)
                    } else {
                        Button(action: {
                            withAnimation {
                                step.imageName = "simulated_image"
                            }
                        }) {
                            Label("Add Photo", systemImage: "photo.badge.plus")
                                .font(.caption2.bold())
                        }
                        .buttonStyle(.bordered)
                        .tint(.accentColor)
                        .controlSize(.mini)
                    }
                }
            }
        }
        .padding(.vertical, 6)
    }
    
    private var simulatedSmallThumbnail: some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(LinearGradient(
                colors: [Color(red: 0.9, green: 0.65, blue: 0.2), Color(red: 0.75, green: 0.45, blue: 0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ))
            .frame(width: 44, height: 44)
            .overlay(
                Image(systemName: "fork.knife")
                    .foregroundColor(.white.opacity(0.8))
                    .font(.caption2)
            )
    }
}

struct RecipeStepRowView: View {
    let index: Int
    @Binding var step: RecipeStep
    
    var body: some View {
        DisclosureGroup(isExpanded: $step.isExpanded) {
            RecipeSubStepListView(subSteps: $step.subSteps)
            
            // Add Breakdown Step Row
            Button(action: {
                withAnimation {
                    step.subSteps.append(RecipeSubStep(text: ""))
                }
            }) {
                HStack(spacing: 6) {
                    Image(systemName: "plus.circle.fill")
                        .font(.caption)
                    Text("Add Breakdown Step")
                        .font(.caption.bold())
                }
                .foregroundColor(.accentColor)
            }
            .padding(.top, 4)
            .buttonStyle(.plain)
        } label: {
            RecipeStepHeaderView(index: index, step: $step)
        }
    }
}

// MARK: - Host Recipe Edit View

struct RecipeEditExperimentView: View {
    @State private var steps: [RecipeStep] = [
        RecipeStep(
            text: "Blender bawang merah, lengkuas, air dan serai sampai halus.",
            imageName: nil,
            subSteps: [
                RecipeSubStep(text: "Kupas bawang merah terlebih dahulu."),
                RecipeSubStep(text: "Potong lengkuas menjadi bagian kecil agar mudah diblender.")
            ],
            isExpanded: true
        ),
        RecipeStep(
            text: "Bersihkan ayam, lalu masukan bumbu halus juga bumbu marinasi. Aduk rata, marinasi selama minimal 30 menit.",
            imageName: "ayam_marinasi",
            subSteps: [
                RecipeSubStep(text: "Cuci ayam dengan air mengalir."),
                RecipeSubStep(text: "Pastikan bumbu marinasi merata ke seluruh bagian ayam.")
            ],
            isExpanded: true
        ),
        RecipeStep(
            text: "Panaskan minyak, goreng ayam di api sedang. Setelah berwarna coklat muda, goreng lagi ayam dengan api besar selama 4 menit sampai golden brown. Angkat dan tiriskan.",
            imageName: nil,
            subSteps: [],
            isExpanded: false
        )
    ]
    
    @State private var editMode: EditMode = .active
    
    var body: some View {
        List {
            Section(
                header: Text("Recipe Steps"),
                footer: Text("Drag steps to reorder. Expand steps inline to add/reorder breakdown sub-steps.")
            ) {
                ForEach($steps) { $step in
                    RecipeStepRowView(index: indexLookup(for: step), step: $step)
                }
                .onDelete { offsets in
                    steps.remove(atOffsets: offsets)
                }
                .onMove { source, destination in
                    steps.move(fromOffsets: source, toOffset: destination)
                }
                
                // Add Main Step Button
                Button(action: {
                    withAnimation {
                        steps.append(RecipeStep(text: "", imageName: nil, subSteps: [], isExpanded: true))
                    }
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.green)
                        Text("Add Main Step")
                            .foregroundColor(.primary)
                            .font(.body.bold())
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Edit Recipe")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                EditButton()
            }
        }
        .environment(\.editMode, $editMode)
    }
    
    private func indexLookup(for step: RecipeStep) -> Int {
        steps.firstIndex(where: { $0.id == step.id }) ?? 0
    }
}

#Preview {
    NavigationStack {
        RecipeEditExperimentView()
    }
}
