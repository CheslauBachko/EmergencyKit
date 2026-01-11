import Foundation

public struct Country: Codable {
    public let iso: String
    public let services: [EmergencyService]
    public let fallbackServiceNumber: String?
    
    public init(iso: String, services: [EmergencyService], fallbackServiceNumber: String?) {
        self.iso = iso
        self.services = services
        self.fallbackServiceNumber = fallbackServiceNumber
    }
}


public extension Country {

    func service(for type: EmergencyServiceType) -> EmergencyService? {
        services.first { $0.types.contains(type) }
    }
    
    var universalNumber: String? {
        fallbackServiceNumber ?? services.first?.number
    }
}
