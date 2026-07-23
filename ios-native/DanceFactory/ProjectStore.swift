import Foundation
import SwiftUI

@MainActor
final class ProjectStore: ObservableObject {
    @Published var project: DanceProject = .starter
    @Published var currentFormationIndex = 0
    @Published var selectedDancerIDs: Set<UUID> = []
    @Published var showDancerNames = true
    @Published var isDirty = false

    var currentFormation: Formation? {
        guard project.formations.indices.contains(currentFormationIndex) else { return nil }
        return project.formations[currentFormationIndex]
    }

    func createProject(name: String) {
        project = DanceProject(name: name.isEmpty ? "Untitled choreography" : name, stageWidth: 12, stageDepth: 8, formations: [Formation(name: "Opening", timestamp: 0)])
        currentFormationIndex = 0
        selectedDancerIDs.removeAll()
        markDirty()
    }

    func addDancer(name: String = "Dancer", color: Int = 0x3B82F6) {
        guard let index = project.formations.indices.contains(currentFormationIndex) ? currentFormationIndex : nil else { return }
        let count = project.formations[index].dancers.count
        project.formations[index].dancers.append(Dancer(name: name.isEmpty ? "Dancer \(count + 1)" : name, x: 0.25 + Double(count % 4) * 0.17, y: 0.35 + Double(count / 4) * 0.17, color: color))
        markDirty()
    }

    func removeSelected() {
        guard project.formations.indices.contains(currentFormationIndex) else { return }
        project.formations[currentFormationIndex].dancers.removeAll { selectedDancerIDs.contains($0.id) }
        selectedDancerIDs.removeAll()
        markDirty()
    }

    func toggleSelection(_ id: UUID, additive: Bool) {
        if !additive { selectedDancerIDs.removeAll() }
        if selectedDancerIDs.contains(id) { selectedDancerIDs.remove(id) } else { selectedDancerIDs.insert(id) }
    }

    func move(_ id: UUID, x: Double, y: Double) {
        guard project.formations.indices.contains(currentFormationIndex), let dancer = project.formations[currentFormationIndex].dancers.firstIndex(where: { $0.id == id }) else { return }
        project.formations[currentFormationIndex].dancers[dancer].x = min(1, max(0, x))
        project.formations[currentFormationIndex].dancers[dancer].y = min(1, max(0, y))
        markDirty()
    }

    func addFormation() {
        let next = project.formations.last.map { $0.timestamp + $0.holdDuration } ?? 0
        let dancers = currentFormation?.dancers ?? []
        project.formations.append(Formation(name: "Keyframe \(project.formations.count + 1)", timestamp: next, dancers: dancers))
        currentFormationIndex = project.formations.count - 1
        selectedDancerIDs.removeAll()
        markDirty()
    }

    func deleteFormation(at index: Int) {
        guard project.formations.count > 1, project.formations.indices.contains(index) else { return }
        project.formations.remove(at: index)
        currentFormationIndex = min(currentFormationIndex, project.formations.count - 1)
        markDirty()
    }

    func applyQuickFormation(_ pattern: QuickPattern) {
        guard let index = project.formations.indices.contains(currentFormationIndex) ? currentFormationIndex : nil else { return }
        let count = project.formations[index].dancers.count
        guard count > 0 else { return }
        for dancerIndex in 0..<count {
            let t = Double(dancerIndex) / Double(max(1, count - 1))
            switch pattern {
            case .line: project.formations[index].dancers[dancerIndex].x = 0.15 + t * 0.7; project.formations[index].dancers[dancerIndex].y = 0.5
            case .v: project.formations[index].dancers[dancerIndex].x = dancerIndex.isMultiple(of: 2) ? 0.25 + t * 0.5 : 0.75 - t * 0.5; project.formations[index].dancers[dancerIndex].y = 0.2 + t * 0.6
            case .circle: let angle = 2 * Double.pi * t; project.formations[index].dancers[dancerIndex].x = 0.5 + cos(angle) * 0.3; project.formations[index].dancers[dancerIndex].y = 0.5 + sin(angle) * 0.3
            }
        }
        markDirty()
    }

    func save(to url: URL) throws {
        try JSONEncoder.pretty.encode(project).write(to: url, options: .atomic)
        isDirty = false
    }

    func load(from url: URL) throws {
        project = try JSONDecoder().decode(DanceProject.self, from: Data(contentsOf: url))
        currentFormationIndex = 0
        selectedDancerIDs.removeAll()
        isDirty = false
    }

    private func markDirty() { isDirty = true; objectWillChange.send() }
}

enum QuickPattern: String, CaseIterable, Identifiable { case line = "Line", v = "V shape", circle = "Circle"; var id: String { rawValue } }

private extension JSONEncoder { static var pretty: JSONEncoder { let encoder = JSONEncoder(); encoder.outputFormatting = [.prettyPrinted, .sortedKeys]; return encoder } }
