import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject private var store: ProjectStore
    @State private var showingNewProject = false
    @State private var showingAddDancer = false
    @State private var showingImporter = false
    @State private var showingExporter = false
    @State private var exportDocument: ProjectDocument?
    @State private var newName = ""
    @State private var dancerName = ""

    var body: some View {
        NavigationSplitView {
            List(selection: Binding<Int?>(get: { store.currentFormationIndex }, set: { store.currentFormationIndex = $0 ?? 0 })) {
                Section("KEYFRAMES") {
                    ForEach(Array(store.project.formations.enumerated()), id: \.element.id) { index, formation in
                        Label { VStack(alignment: .leading) { Text(formation.name); Text(time(formation.timestamp)).font(.caption).foregroundStyle(.secondary) } } icon: { Image(systemName: formation.frameType == .transition ? "arrow.triangle.2.circlepath" : "circle.fill").foregroundStyle(formation.frameType == .hold ? .green : .red) }.tag(index)
                            .swipeActions { Button(role: .destructive) { store.deleteFormation(at: index) } label: { Label("Delete", systemImage: "trash") } }
                    }
                }
            }
            .navigationTitle(store.project.name)
            .toolbar { ToolbarItemGroup(placement: .topBarLeading) { Button { showingNewProject = true } label: { Image(systemName: "plus") }; Button { showingImporter = true } label: { Image(systemName: "folder") } }; ToolbarItem(placement: .topBarTrailing) { Button { exportDocument = ProjectDocument(project: store.project); showingExporter = true } label: { Image(systemName: "square.and.arrow.up") }.disabled(store.isDirty == false && store.project.formations.isEmpty) } }
        } detail: {
            VStack(spacing: 0) {
                HStack { Text(store.currentFormation?.name ?? "No keyframe").font(.title2.bold()); Spacer(); Menu { ForEach(QuickPattern.allCases) { pattern in Button(pattern.rawValue) { store.applyQuickFormation(pattern) } } } label: { Label("Arrange", systemImage: "wand.and.stars") }; Button { showingAddDancer = true } label: { Label("Add dancer", systemImage: "person.badge.plus") }; Button(role: .destructive) { store.removeSelected() } label: { Image(systemName: "trash") }.disabled(store.selectedDancerIDs.isEmpty) }.padding()
                StageView().padding(.horizontal)
                HStack { Text("TIMELINE").font(.caption.bold()).foregroundStyle(.secondary); Spacer(); Button { store.addFormation() } label: { Label("Add keyframe", systemImage: "plus") } }.padding(.horizontal).padding(.top, 12)
                TimelineView().frame(height: 86).padding(.horizontal)
                DancerListView().frame(maxHeight: 190)
            }
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Text(store.isDirty ? "Unsaved changes" : "Saved").font(.caption).foregroundStyle(store.isDirty ? .orange : .secondary) } }
        }
        .fileImporter(isPresented: $showingImporter, allowedContentTypes: [.json]) { result in
            if case .success(let url) = result {
                let granted = url.startAccessingSecurityScopedResource()
                defer { if granted { url.stopAccessingSecurityScopedResource() } }
                try? store.load(from: url)
            }
        }
        .fileExporter(isPresented: $showingExporter, document: exportDocument, contentType: .json, defaultFilename: store.project.name) { _ in }
        .sheet(isPresented: $showingNewProject) { Form { TextField("Project name", text: $newName); Button("Create") { store.createProject(name: newName); showingNewProject = false } }.padding().presentationDetents([.medium]) }
        .sheet(isPresented: $showingAddDancer) { Form { TextField("Dancer name", text: $dancerName); Button("Add") { store.addDancer(name: dancerName); dancerName = ""; showingAddDancer = false } }.padding().presentationDetents([.medium]) }
    }

    private func time(_ milliseconds: Int) -> String { String(format: "%d:%02d", milliseconds / 60_000, (milliseconds / 1_000) % 60) }
}

struct StageView: View {
    @EnvironmentObject private var store: ProjectStore
    var body: some View {
        GeometryReader { proxy in
            ZStack {
                RoundedRectangle(cornerRadius: 14).fill(Color.black.opacity(0.88))
                Canvas { context, size in
                    for step in 1..<10 { let x = size.width * CGFloat(step) / 10; context.stroke(Path { $0.move(to: CGPoint(x: x, y: 0)); $0.addLine(to: CGPoint(x: x, y: size.height)) }, with: .color(.white.opacity(0.08))) }
                    for step in 1..<8 { let y = size.height * CGFloat(step) / 8; context.stroke(Path { $0.move(to: CGPoint(x: 0, y: y)); $0.addLine(to: CGPoint(x: size.width, y: y)) }, with: .color(.white.opacity(0.08))) }
                }
                ForEach(store.currentFormation?.dancers ?? []) { dancer in
                    Circle().fill(dancer.swiftUIColor).frame(width: 38, height: 38).overlay(Circle().stroke(store.selectedDancerIDs.contains(dancer.id) ? .white : .clear, lineWidth: 3)).overlay { if store.showDancerNames { Text(dancer.name).font(.caption2).foregroundStyle(.white).offset(y: 27) } }.position(x: CGFloat(dancer.x) * proxy.size.width, y: CGFloat(dancer.y) * proxy.size.height).gesture(DragGesture().onChanged { value in store.move(dancer.id, x: value.location.x / proxy.size.width, y: value.location.y / proxy.size.height) }).onTapGesture { store.toggleSelection(dancer.id, additive: false) }
                }
                if (store.currentFormation?.dancers ?? []).isEmpty { Text("Add dancers to begin").foregroundStyle(.white.opacity(0.65)) }
            }
        }.aspectRatio(1.45, contentMode: .fit)
    }
}

struct TimelineView: View {
    @EnvironmentObject private var store: ProjectStore
    var body: some View { ScrollView(.horizontal) { HStack(spacing: 10) { ForEach(Array(store.project.formations.enumerated()), id: \.element.id) { index, formation in Button { store.currentFormationIndex = index } label: { VStack { Rectangle().fill(index == store.currentFormationIndex ? .blue : .gray.opacity(0.35)).frame(width: 94, height: 8); Text(formation.name).font(.caption); Text("\(formation.timestamp) ms").font(.caption2).foregroundStyle(.secondary) }.frame(width: 100) }.buttonStyle(.plain) } } }.scrollIndicators(.hidden) }
}

struct DancerListView: View {
    @EnvironmentObject private var store: ProjectStore
    var body: some View { List(store.currentFormation?.dancers ?? []) { dancer in HStack { Circle().fill(dancer.swiftUIColor).frame(width: 12, height: 12); Text(dancer.name); Spacer(); Text("x \(dancer.x, specifier: "%.2f")  y \(dancer.y, specifier: "%.2f")").font(.caption).foregroundStyle(.secondary) }.contentShape(Rectangle()).onTapGesture { store.toggleSelection(dancer.id, additive: false) } }.listStyle(.plain) }
}

struct ProjectDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var project: DanceProject
    init(project: DanceProject) { self.project = project }
    init(configuration: ReadConfiguration) throws { project = try JSONDecoder().decode(DanceProject.self, from: configuration.file.regularFileContents ?? Data()) }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper { FileWrapper(regularFileWithContents: try Self.encode(project)) }
}

private extension ProjectDocument {
    static func encode(_ project: DanceProject) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(project)
    }
}
