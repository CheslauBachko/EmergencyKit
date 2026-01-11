import Foundation

public enum EmergencyKitError: Error, LocalizedError, Equatable {
    case dataFileNotFound
    case countryNotFound(String)
    
    public var errorDescription: String? {
        switch self {
        case .dataFileNotFound:
            return "Emergency numbers data file not found"
        case .countryNotFound(let iso):
            return "Country with ISO code '\(iso)' not found"
        }
    }
}
