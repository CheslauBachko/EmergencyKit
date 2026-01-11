import Foundation

public protocol EmergencyDataSource {
    func loadCountry(iso: String) throws -> Country
    func loadAllCountries() throws -> [Country]
}

public struct CompositeEmergencyDataSource: EmergencyDataSource {
    private let sources: [EmergencyDataSource]
    
    public init(sources: [EmergencyDataSource]) {
        self.sources = sources
    }
    
    public func loadAllCountries() throws -> [Country] {
        var countriesMap: [String: Country] = [:]
        
        for source in sources {
            let countries = try source.loadAllCountries()
            for country in countries {
                countriesMap[country.iso.uppercased()] = country
            }
        }
        
        return Array(countriesMap.values)
    }
    
    public func loadCountry(iso: String) throws -> Country {
        for source in sources.reversed() {
            if let country = try? source.loadCountry(iso: iso) {
                return country
            }
        }
        throw EmergencyKitError.countryNotFound(iso)
    }
}


public struct BundleEmergencyDataSource: EmergencyDataSource {
    
    private let bundle: Bundle
    private let fileName: String
    
    public init() {
        self.init(bundle: .module, fileName: "emergency_numbers")
    }
    
    public init(bundle: Bundle, fileName: String) {
        self.bundle = bundle
        self.fileName = fileName
    }
    
    public func loadAllCountries() throws -> [Country] {
        guard let url = bundle.url(forResource: fileName, withExtension: "json") else {
            throw EmergencyKitError.dataFileNotFound
        }
        let data = try Data(contentsOf: url)
        let container = try JSONDecoder().decode(EmergencyDataContainer.self, from: data)
        return container.countries
    }
    
    public func loadCountry(iso: String) throws -> Country {
        let countries = try loadAllCountries()
        guard let country = countries.first(where: { $0.iso.uppercased() == iso.uppercased() }) else {
            throw EmergencyKitError.countryNotFound(iso)
        }
        return country
    }
}

public struct InMemoryEmergencyDataSource: EmergencyDataSource {
    private let countries: [Country]
    
    public init(countries: [Country]) {
        self.countries = countries
    }
    
    public func loadAllCountries() throws -> [Country] {
        countries
    }
    
    public func loadCountry(iso: String) throws -> Country {
        guard let country = countries.first(where: { $0.iso.uppercased() == iso.uppercased() }) else {
            throw EmergencyKitError.countryNotFound(iso)
        }
        return country
    }
}
