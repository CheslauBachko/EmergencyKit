import Foundation

public struct EmergencyNumberProvider {
    
    private let dataSource: EmergencyDataSource
    
    public init(dataSource: EmergencyDataSource = BundleEmergencyDataSource()) {
        self.dataSource = dataSource
    }
    
    public func getCurrentCountryServices() throws -> Country {
        let countryCode = currentCountryCode()
        return try getServices(for: countryCode)
    }
    
    public func getServices(for countryCode: String) throws -> Country {
        try dataSource.loadCountry(iso: countryCode)
    }
    
    public func getService(for type: EmergencyServiceType, countryCode: String? = nil) throws -> EmergencyService? {
        let country = countryCode != nil 
            ? try getServices(for: countryCode!)
            : try getCurrentCountryServices()
        return country.services.first { $0.types.contains(type) }
    }
    
    public func availableCountries() throws -> [Country] {
        try dataSource.loadAllCountries()
    }
    
    public func currentCountryCode() -> String {
        if #available(iOS 16, *) {
            Locale.current.region?.identifier ?? "US"
        } else {
            Locale.current.identifier
        }
    }
}

