import Foundation
import SwiftData

@Model
final class TranscriptioniOS {
    var id: UUID
    var text: String
    var date: Date
    var duration: TimeInterval
    var appName: String?
    var bundleIdentifier: String?
    var isFavorite: Bool
    
    init(text: String, date: Date = Date(), duration: TimeInterval = 0, appName: String? = nil, bundleIdentifier: String? = nil, isFavorite: Bool = false) {
        self.id = UUID()
        self.text = text
        self.date = date
        self.duration = duration
        self.appName = appName
        self.bundleIdentifier = bundleIdentifier
        self.isFavorite = isFavorite
    }
}