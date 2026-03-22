import Foundation

extension Date {
    var relativeFormatted: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: self, relativeTo: .now)
    }

    var shortFormatted: String {
        formatted(date: .abbreviated, time: .omitted)
    }

    var mediumFormatted: String {
        formatted(date: .long, time: .shortened)
    }
}
