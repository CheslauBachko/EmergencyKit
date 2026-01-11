import Testing
import Foundation
@testable import EmergencyKit

@Suite("EmergencyKit Complete Test Suite")
struct EmergencyKitTests {
    
    // MARK: - EmergencyService Tests
    
    @Suite("EmergencyService Tests")
    struct EmergencyServiceTests {
        
        @Test("EmergencyService initialization")
        func initialization() {
            let service = EmergencyService(number: "112", types: [.police, .ambulance])
            
            #expect(service.number == "112")
            #expect(service.types.count == 2)
            #expect(service.types.contains(.police))
            #expect(service.types.contains(.ambulance))
        }
        
        @Test("EmergencyService callURL generation")
        func callURL() {
            let service = EmergencyService(number: "911", types: [.police])
            let url = service.callURL
            
            #expect(url != nil)
            #expect(url?.absoluteString == "tel://911")
        }
        
        @Test("EmergencyService with special characters in number")
        func callURLWithSpecialCharacters() {
            let service = EmergencyService(number: "+1-800-123-4567", types: [.ambulance])
            let url = service.callURL
            
            #expect(url != nil)
            #expect(url?.absoluteString == "tel://+1-800-123-4567")
        }
        
        @Test("EmergencyService JSON encoding")
        func jsonEncoding() throws {
            let service = EmergencyService(number: "112", types: [.police, .fire])
            
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.sortedKeys, .prettyPrinted]
            let data = try encoder.encode(service)
            let json = String(data: data, encoding: .utf8)
            
            #expect(json?.contains("\"number\" : \"112\"") == true)
            #expect(json?.contains("police") == true)
            #expect(json?.contains("fire") == true)
        }
        
        @Test("EmergencyService JSON decoding")
        func jsonDecoding() throws {
            let json = """
            {
                "number": "999",
                "types": ["ambulance", "fire"]
            }
            """
            
            let data = Data(json.utf8)
            let service = try JSONDecoder().decode(EmergencyService.self, from: data)
            
            #expect(service.number == "999")
            #expect(service.types.count == 2)
            #expect(service.types.contains(.ambulance))
            #expect(service.types.contains(.fire))
        }
    }
    
    // MARK: - Country Tests
    
    @Suite("Country Tests")
    struct CountryTests {
        
        @Test("Country initialization")
        func initialization() {
            let service = EmergencyService(number: "112", types: [.police])
            let country = Country(iso: "US", services: [service], fallbackServiceNumber: "911")
            
            #expect(country.iso == "US")
            #expect(country.services.count == 1)
            #expect(country.fallbackServiceNumber == "911")
        }
        
        @Test("Country service(for:) returns correct service")
        func serviceForType() {
            let policeService = EmergencyService(number: "110", types: [.police])
            let ambulanceService = EmergencyService(number: "112", types: [.ambulance])
            let country = Country(iso: "DE", services: [policeService, ambulanceService], fallbackServiceNumber: nil)
            
            let foundPolice = country.service(for: .police)
            #expect(foundPolice?.number == "110")
            
            let foundAmbulance = country.service(for: .ambulance)
            #expect(foundAmbulance?.number == "112")
        }
        
        @Test("Country service(for:) returns nil when type not found")
        func serviceForTypeNotFound() {
            let policeService = EmergencyService(number: "110", types: [.police])
            let country = Country(iso: "DE", services: [policeService], fallbackServiceNumber: nil)
            
            let foundFire = country.service(for: .fire)
            #expect(foundFire == nil)
        }
        
        @Test("Country service(for:) with custom types")
        func serviceForCustomType() {
            let gasService = EmergencyService(number: "104", types: [.custom("gasService")])
            let country = Country(iso: "RU", services: [gasService], fallbackServiceNumber: nil)
            
            let found = country.service(for: .custom("gasService"))
            #expect(found?.number == "104")
        }
        
        @Test("Country universalNumber returns fallback when available")
        func universalNumberWithFallback() {
            let service = EmergencyService(number: "110", types: [.police])
            let country = Country(iso: "EU", services: [service], fallbackServiceNumber: "112")
            
            #expect(country.universalNumber == "112")
        }
        
        @Test("Country universalNumber returns first service when no fallback")
        func universalNumberWithoutFallback() {
            let service1 = EmergencyService(number: "911", types: [.police])
            let service2 = EmergencyService(number: "112", types: [.ambulance])
            let country = Country(iso: "US", services: [service1, service2], fallbackServiceNumber: nil)
            
            #expect(country.universalNumber == "911")
        }
        
        @Test("Country universalNumber returns nil when no services")
        func universalNumberWithNoServices() {
            let country = Country(iso: "XX", services: [], fallbackServiceNumber: nil)
            
            #expect(country.universalNumber == nil)
        }
        
        @Test("Country JSON encoding")
        func jsonEncoding() throws {
            let service = EmergencyService(number: "112", types: [.police])
            let country = Country(iso: "EU", services: [service], fallbackServiceNumber: "112")
            
            let encoder = JSONEncoder()
            encoder.outputFormatting = .sortedKeys
            let data = try encoder.encode(country)
            let json = String(data: data, encoding: .utf8)
            
            #expect(json?.contains("\"iso\":\"EU\"") == true)
            #expect(json?.contains("\"fallbackServiceNumber\":\"112\"") == true)
        }
        
        @Test("Country JSON decoding")
        func jsonDecoding() throws {
            let json = """
            {
                "iso": "GB",
                "services": [
                    {
                        "number": "999",
                        "types": ["police", "ambulance", "fire"]
                    }
                ],
                "fallbackServiceNumber": "112"
            }
            """
            
            let data = Data(json.utf8)
            let country = try JSONDecoder().decode(Country.self, from: data)
            
            #expect(country.iso == "GB")
            #expect(country.services.count == 1)
            #expect(country.services[0].number == "999")
            #expect(country.fallbackServiceNumber == "112")
        }
        
        @Test("Country JSON decoding without fallback")
        func jsonDecodingWithoutFallback() throws {
            let json = """
            {
                "iso": "JP",
                "services": [
                    {
                        "number": "110",
                        "types": ["police"]
                    }
                ],
                "fallbackServiceNumber": null
            }
            """
            
            let data = Data(json.utf8)
            let country = try JSONDecoder().decode(Country.self, from: data)
            
            #expect(country.iso == "JP")
            #expect(country.fallbackServiceNumber == nil)
        }
    }
    
    // MARK: - EmergencyKitError Tests
    
    @Suite("EmergencyKitError Tests")
    struct EmergencyKitErrorTests {
        
        @Test("dataFileNotFound error description")
        func dataFileNotFoundDescription() {
            let error = EmergencyKitError.dataFileNotFound
            
            #expect(error.errorDescription == "Emergency numbers data file not found")
        }
        
        @Test("countryNotFound error description")
        func countryNotFoundDescription() {
            let error = EmergencyKitError.countryNotFound("US")
            
            #expect(error.errorDescription == "Country with ISO code 'US' not found")
        }
        
        @Test("EmergencyKitError is Error type")
        func errorType() {
            let error: Error = EmergencyKitError.dataFileNotFound
            
            #expect(error is EmergencyKitError)
        }
        
        @Test("EmergencyKitError is LocalizedError")
        func localizedError() {
            let error: LocalizedError = EmergencyKitError.countryNotFound("XX")
            
            #expect(error.errorDescription != nil)
        }
    }
    
    // MARK: - InMemoryEmergencyDataSource Tests
    
    @Suite("InMemoryEmergencyDataSource Tests")
    struct InMemoryDataSourceTests {
        
        let testCountries: [Country] = [
            Country(iso: "US", services: [
                EmergencyService(number: "911", types: [.police, .ambulance, .fire])
            ], fallbackServiceNumber: "911"),
            Country(iso: "EU", services: [
                EmergencyService(number: "112", types: [.police, .ambulance, .fire])
            ], fallbackServiceNumber: "112"),
            Country(iso: "JP", services: [
                EmergencyService(number: "110", types: [.police]),
                EmergencyService(number: "119", types: [.ambulance, .fire])
            ], fallbackServiceNumber: nil)
        ]
        
        @Test("InMemoryEmergencyDataSource loadAllCountries")
        func loadAllCountries() throws {
            let dataSource = InMemoryEmergencyDataSource(countries: testCountries)
            let countries = try dataSource.loadAllCountries()
            
            #expect(countries.count == 3)
            #expect(countries.contains(where: { $0.iso == "US" }))
            #expect(countries.contains(where: { $0.iso == "EU" }))
            #expect(countries.contains(where: { $0.iso == "JP" }))
        }
        
        @Test("InMemoryEmergencyDataSource loadCountry with valid ISO")
        func loadCountryValid() throws {
            let dataSource = InMemoryEmergencyDataSource(countries: testCountries)
            let country = try dataSource.loadCountry(iso: "US")
            
            #expect(country.iso == "US")
            #expect(country.fallbackServiceNumber == "911")
        }
        
        @Test("InMemoryEmergencyDataSource loadCountry case-insensitive")
        func loadCountryCaseInsensitive() throws {
            let dataSource = InMemoryEmergencyDataSource(countries: testCountries)
            
            let country1 = try dataSource.loadCountry(iso: "us")
            #expect(country1.iso == "US")
            
            let country2 = try dataSource.loadCountry(iso: "Us")
            #expect(country2.iso == "US")
            
            let country3 = try dataSource.loadCountry(iso: "US")
            #expect(country3.iso == "US")
        }
        
        @Test("InMemoryEmergencyDataSource loadCountry throws on invalid ISO")
        func loadCountryInvalid() throws {
            let dataSource = InMemoryEmergencyDataSource(countries: testCountries)
            
            #expect(throws: EmergencyKitError.self) {
                try dataSource.loadCountry(iso: "XX")
            }
        }
        
        @Test("InMemoryEmergencyDataSource with empty countries")
        func emptyCountries() throws {
            let dataSource = InMemoryEmergencyDataSource(countries: [])
            let countries = try dataSource.loadAllCountries()
            
            #expect(countries.isEmpty)
        }
    }
    
    // MARK: - CompositeEmergencyDataSource Tests
    
    @Suite("CompositeEmergencyDataSource Tests")
    struct CompositeDataSourceTests {
        
        let usCountry = Country(iso: "US", services: [
            EmergencyService(number: "911", types: [.police])
        ], fallbackServiceNumber: "911")
        
        let euCountry = Country(iso: "EU", services: [
            EmergencyService(number: "112", types: [.police])
        ], fallbackServiceNumber: "112")
        
        let jpCountry = Country(iso: "JP", services: [
            EmergencyService(number: "110", types: [.police])
        ], fallbackServiceNumber: nil)
        
        @Test("CompositeEmergencyDataSource combines multiple sources")
        func combineMultipleSources() throws {
            let source1 = InMemoryEmergencyDataSource(countries: [usCountry])
            let source2 = InMemoryEmergencyDataSource(countries: [euCountry])
            let source3 = InMemoryEmergencyDataSource(countries: [jpCountry])
            
            let composite = CompositeEmergencyDataSource(sources: [source1, source2, source3])
            let countries = try composite.loadAllCountries()
            
            #expect(countries.count == 3)
            #expect(countries.contains(where: { $0.iso == "US" }))
            #expect(countries.contains(where: { $0.iso == "EU" }))
            #expect(countries.contains(where: { $0.iso == "JP" }))
        }
        
        @Test("CompositeEmergencyDataSource handles overlapping countries")
        func overlappingCountries() throws {
            let usCountryV1 = Country(iso: "US", services: [
                EmergencyService(number: "911", types: [.police])
            ], fallbackServiceNumber: "911")
            
            let usCountryV2 = Country(iso: "US", services: [
                EmergencyService(number: "999", types: [.police])
            ], fallbackServiceNumber: "999")
            
            let source1 = InMemoryEmergencyDataSource(countries: [usCountryV1])
            let source2 = InMemoryEmergencyDataSource(countries: [usCountryV2])
            
            let composite = CompositeEmergencyDataSource(sources: [source1, source2])
            let countries = try composite.loadAllCountries()
            
            // Should only have one US entry
            #expect(countries.count == 1)
            #expect(countries[0].iso.uppercased() == "US")
        }
        
        @Test("CompositeEmergencyDataSource loadCountry from first available source")
        func loadCountryFromFirstSource() throws {
            let source1 = InMemoryEmergencyDataSource(countries: [usCountry])
            let source2 = InMemoryEmergencyDataSource(countries: [euCountry])
            
            let composite = CompositeEmergencyDataSource(sources: [source1, source2])
            
            let us = try composite.loadCountry(iso: "US")
            #expect(us.iso == "US")
            
            let eu = try composite.loadCountry(iso: "EU")
            #expect(eu.iso == "EU")
        }
        
        @Test("CompositeEmergencyDataSource loadCountry reversed order priority")
        func loadCountryReversedPriority() throws {
            let usCountryV1 = Country(iso: "US", services: [
                EmergencyService(number: "911", types: [.police])
            ], fallbackServiceNumber: "911")
            
            let usCountryV2 = Country(iso: "US", services: [
                EmergencyService(number: "999", types: [.police])
            ], fallbackServiceNumber: "999")
            
            let source1 = InMemoryEmergencyDataSource(countries: [usCountryV1])
            let source2 = InMemoryEmergencyDataSource(countries: [usCountryV2])
            
            // Sources are checked in reversed order for loadCountry
            let composite = CompositeEmergencyDataSource(sources: [source1, source2])
            let country = try composite.loadCountry(iso: "US")
            
            // Should get the one from source2 (last source checked first)
            #expect(country.fallbackServiceNumber == "999")
        }
        
        @Test("CompositeEmergencyDataSource throws when country not found")
        func countryNotFound() throws {
            let source1 = InMemoryEmergencyDataSource(countries: [usCountry])
            let source2 = InMemoryEmergencyDataSource(countries: [euCountry])
            
            let composite = CompositeEmergencyDataSource(sources: [source1, source2])
            
            #expect(throws: EmergencyKitError.self) {
                try composite.loadCountry(iso: "XX")
            }
        }
        
        @Test("CompositeEmergencyDataSource with empty sources")
        func emptySources() throws {
            let composite = CompositeEmergencyDataSource(sources: [])
            let countries = try composite.loadAllCountries()
            
            #expect(countries.isEmpty)
        }
        
        @Test("CompositeEmergencyDataSource case-insensitive ISO matching")
        func caseInsensitiveISO() throws {
            let source = InMemoryEmergencyDataSource(countries: [usCountry])
            let composite = CompositeEmergencyDataSource(sources: [source])
            
            let country1 = try composite.loadCountry(iso: "us")
            #expect(country1.iso == "US")
            
            let country2 = try composite.loadCountry(iso: "US")
            #expect(country2.iso == "US")
        }
    }
    
    // MARK: - EmergencyDataContainer Tests
    
    @Suite("EmergencyDataContainer Tests")
    struct EmergencyDataContainerTests {
        
        @Test("EmergencyDataContainer JSON decoding")
        func jsonDecoding() throws {
            let json = """
            {
                "countries": [
                    {
                        "iso": "US",
                        "services": [
                            {
                                "number": "911",
                                "types": ["police", "ambulance", "fire"]
                            }
                        ],
                        "fallbackServiceNumber": "911"
                    },
                    {
                        "iso": "EU",
                        "services": [
                            {
                                "number": "112",
                                "types": ["police", "ambulance", "fire"]
                            }
                        ],
                        "fallbackServiceNumber": "112"
                    }
                ]
            }
            """
            
            let data = Data(json.utf8)
            let container = try JSONDecoder().decode(EmergencyDataContainer.self, from: data)
            
            #expect(container.countries.count == 2)
            #expect(container.countries[0].iso == "US")
            #expect(container.countries[1].iso == "EU")
        }
        
        @Test("EmergencyDataContainer with empty countries")
        func emptyCountries() throws {
            let json = """
            {
                "countries": []
            }
            """
            
            let data = Data(json.utf8)
            let container = try JSONDecoder().decode(EmergencyDataContainer.self, from: data)
            
            #expect(container.countries.isEmpty)
        }
        
        @Test("EmergencyDataContainer JSON encoding")
        func jsonEncoding() throws {
            let countries = [
                Country(iso: "US", services: [
                    EmergencyService(number: "911", types: [.police])
                ], fallbackServiceNumber: "911")
            ]
            
            let container = EmergencyDataContainer(countries: countries)
            
            let encoder = JSONEncoder()
            let data = try encoder.encode(container)
            let json = String(data: data, encoding: .utf8)
            
            #expect(json?.contains("US") == true)
            #expect(json?.contains("911") == true)
        }
    }
    
    // MARK: - Integration Tests
    
    @Suite("Integration Tests")
    struct IntegrationTests {
        
        @Test("End-to-end: Create country, encode, decode, verify")
        func endToEndCountryFlow() throws {
            // Create
            let originalService = EmergencyService(
                number: "112",
                types: [.police, .ambulance, .fire, .custom("gasService")]
            )
            let originalCountry = Country(
                iso: "DE",
                services: [originalService],
                fallbackServiceNumber: "112"
            )
            
            // Encode
            let encoder = JSONEncoder()
            let data = try encoder.encode(originalCountry)
            
            // Decode
            let decoder = JSONDecoder()
            let decodedCountry = try decoder.decode(Country.self, from: data)
            
            // Verify
            #expect(decodedCountry.iso == originalCountry.iso)
            #expect(decodedCountry.services.count == originalCountry.services.count)
            #expect(decodedCountry.services[0].number == originalService.number)
            #expect(decodedCountry.services[0].types.count == originalService.types.count)
            #expect(decodedCountry.fallbackServiceNumber == originalCountry.fallbackServiceNumber)
            
            // Verify custom type survived round-trip
            #expect(decodedCountry.services[0].types.contains(.custom("gasService")))
        }
        
        @Test("End-to-end: DataSource with complex scenario")
        func endToEndDataSourceFlow() throws {
            // Setup multiple countries with various services
            let countries = [
                Country(iso: "US", services: [
                    EmergencyService(number: "911", types: [.police, .ambulance, .fire])
                ], fallbackServiceNumber: "911"),
                Country(iso: "RU", services: [
                    EmergencyService(number: "102", types: [.police]),
                    EmergencyService(number: "103", types: [.ambulance]),
                    EmergencyService(number: "101", types: [.fire]),
                    EmergencyService(number: "104", types: [.custom("gasService")])
                ], fallbackServiceNumber: "112")
            ]
            
            let dataSource = InMemoryEmergencyDataSource(countries: countries)
            
            // Test loading all
            let allCountries = try dataSource.loadAllCountries()
            #expect(allCountries.count == 2)
            
            // Test loading specific country
            let russia = try dataSource.loadCountry(iso: "RU")
            #expect(russia.services.count == 4)
            
            // Test finding specific service type
            let gasService = russia.service(for: .custom("gasService"))
            #expect(gasService?.number == "104")
            
            // Test universal number
            #expect(russia.universalNumber == "112")
            
            // Test call URL
            let policeService = russia.service(for: .police)
            #expect(policeService?.callURL?.absoluteString == "tel://102")
        }
        
        @Test("End-to-end: Composite data source with overrides")
        func endToEndCompositeOverrides() throws {
            // Base data
            let baseCountries = [
                Country(iso: "US", services: [
                    EmergencyService(number: "911", types: [.police])
                ], fallbackServiceNumber: "911"),
                Country(iso: "EU", services: [
                    EmergencyService(number: "112", types: [.police])
                ], fallbackServiceNumber: "112")
            ]
            
            // Override/additional data
            let overrideCountries = [
                Country(iso: "US", services: [
                    EmergencyService(number: "911", types: [.police, .ambulance, .fire])
                ], fallbackServiceNumber: "911")
            ]
            
            let baseSource = InMemoryEmergencyDataSource(countries: baseCountries)
            let overrideSource = InMemoryEmergencyDataSource(countries: overrideCountries)
            
            let composite = CompositeEmergencyDataSource(sources: [baseSource, overrideSource])
            
            // Should get the override version when loading specific country
            let us = try composite.loadCountry(iso: "US")
            #expect(us.services[0].types.count == 3)
            
            // EU should still be available
            let eu = try composite.loadCountry(iso: "EU")
            #expect(eu.iso == "EU")
        }
    }
}

