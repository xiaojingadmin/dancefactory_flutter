import Foundation
import SwiftUI

struct Dancer: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var x: Double
    var y: Double
    var color: Int

    init(id: UUID = UUID(), name: String, x: Double, y: Double, color: Int = 0x3B82F6) {
        self.id = id
        self.name = name
        self.x = x
        self.y = y
        self.color = color
    }

    var swiftUIColor: Color { Color(red: Double((color >> 16) & 255) / 255, green: Double((color >> 8) & 255) / 255, blue: Double(color & 255) / 255) }
}

enum FrameType: String, Codable, CaseIterable {
    case normal, hold, transition
}

struct Formation: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var timestamp: Int
    var holdDuration: Int
    var duration: Int
    var frameType: FrameType
    var dancers: [Dancer]
    var notes: String

    init(id: UUID = UUID(), name: String, timestamp: Int, holdDuration: Int = 4_000, duration: Int = 0, frameType: FrameType = .normal, dancers: [Dancer] = [], notes: String = "") {
        self.id = id
        self.name = name
        self.timestamp = timestamp
        self.holdDuration = holdDuration
        self.duration = duration
        self.frameType = frameType
        self.dancers = dancers
        self.notes = notes
    }
}

struct DanceProject: Codable {
    var name: String
    var stageWidth: Double
    var stageDepth: Double
    var formations: [Formation]

    static var starter: DanceProject {
        DanceProject(name: "New choreography", stageWidth: 12, stageDepth: 8, formations: [Formation(name: "Opening", timestamp: 0)])
    }
}
