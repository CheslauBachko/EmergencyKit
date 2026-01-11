import Foundation

public enum EmergencyServiceType: Codable, Equatable, Hashable {
    case police
    case ambulance
    case fire
    case unspecified
    case mountainRescue
    case marineGuard
    case custom(String)
    
    // MARK: - Codable
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let rawValue = try container.decode(String.self)
        
        switch rawValue {
        case "police": self = .police
        case "ambulance": self = .ambulance
        case "fire": self = .fire
        case "unspecified": self = .unspecified
        case "mountainRescue": self = .mountainRescue
        case "marineGuard": self = .marineGuard
        default: self = .custom(rawValue)
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
    
    // MARK: - Raw Value
    public var rawValue: String {
        switch self {
        case .police: return "police"
        case .ambulance: return "ambulance"
        case .fire: return "fire"
        case .unspecified: return "unspecified"
        case .mountainRescue: return "mountainRescue"
        case .marineGuard: return "marineGuard"
        case .custom(let value): return value
        }
    }
    
    // MARK: - Convenience
    public init(rawValue: String) {
        switch rawValue {
        case "police": self = .police
        case "ambulance": self = .ambulance
        case "fire": self = .fire
        case "unspecified": self = .unspecified
        case "mountainRescue": self = .mountainRescue
        case "marineGuard": self = .marineGuard
        default: self = .custom(rawValue)
        }
    }
    
    public var isStandard: Bool {
        if case .custom = self {
            return false
        }
        return true
    }
    
    public var isCustom: Bool {
        !isStandard
    }
}
