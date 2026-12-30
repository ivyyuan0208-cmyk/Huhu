import Foundation

enum Entry: String, Codable {
    case dry, drank
}

struct Journal: Codable {
    private(set) var days: [String: Entry] = [:]

    static func key(_ date: Date, zone: TimeZone = .current) -> String {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = zone
        let parts = cal.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year!, parts.month!, parts.day!)
    }

    var total: Int { days.values.filter { $0 == .dry }.count }

    mutating func set(_ entry: Entry?, on date: Date) {
        days[Self.key(date)] = entry
    }

    static func read(_ url: URL) throws -> Self {
        if !FileManager.default.fileExists(atPath: url.path) { return Journal() }
        return try JSONDecoder().decode(Self.self, from: Data(contentsOf: url))
    }

    func save(_ url: URL) throws {
        try JSONEncoder().encode(self).write(to: url, options: .atomic)
    }
}
