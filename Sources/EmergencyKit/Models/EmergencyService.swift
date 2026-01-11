import Foundation

public struct EmergencyService: Codable {
    public let number: String
    public let types: [EmergencyServiceType]
    
    public init(number: String, types: [EmergencyServiceType]) {
        self.number = number
        self.types = types
    }
}

public extension EmergencyService {

    var callURL: URL? {
        URL(string: "tel://\(number)")
    }
}
