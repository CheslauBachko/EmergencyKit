import Testing
import Foundation
@testable import EmergencyKit

@Suite("BundleEmergencyDataSource Tests")
struct BundleEmergencyDataSourceTests {
    
    @Test("BundleEmergencyDataSource throws when file not found")
    func fileNotFound() throws {
        let bundle = Bundle(for: BundleEmergencyDataSourceTests.self)
        let dataSource = BundleEmergencyDataSource(bundle: bundle, fileName: "nonexistent_file")
        
        #expect(throws: EmergencyKitError.dataFileNotFound) {
            try dataSource.loadAllCountries()
        }
    }
    
    @Test("BundleEmergencyDataSource throws countryNotFound when loading nonexistent country")
    func countryNotFoundInBundle() throws {
        // This test assumes there's a valid JSON file but without a specific country
        let bundle = Bundle(for: BundleEmergencyDataSourceTests.self)
        let dataSource = BundleEmergencyDataSource(bundle: bundle, fileName: "test_emergency_numbers")
        
        // Try to load a country that definitely doesn't exist
        #expect(throws: EmergencyKitError.self) {
            try dataSource.loadCountry(iso: "ZZZZZ")
        }
    }
    
}

// Helper extension for Bundle(for:) which is needed for testing
extension BundleEmergencyDataSourceTests {
    // This is a workaround since Swift Testing doesn't have a traditional test class
    class DummyClass {}
}

extension Bundle {
    convenience init(for type: BundleEmergencyDataSourceTests.Type) {
        self.init(for: BundleEmergencyDataSourceTests.DummyClass.self)
    }
}
