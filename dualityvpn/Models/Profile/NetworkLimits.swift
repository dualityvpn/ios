import Foundation

struct NetworkLimits: Codable, Equatable {
    enum CodingKeys: String, CodingKey {
        case limits
        case isOnline = "is_online"
        case isSuspended = "is_suspended"
    }

    let limits: Limits
    let isOnline: Bool?
    let isSuspended: Bool?
}

struct Limits: Codable, Equatable {
    enum CodingKeys: String, CodingKey {
        case currentUsage = "current_usage"
        case maxUsage = "max_usage"
        case nextReset = "next_reset"
    }

    let currentUsage: Int
    let maxUsage: Int?
    let nextReset: Date?

    static var empty: Limits {
        Limits(currentUsage: 0, maxUsage: 100000, nextReset: Date())
    }
}
