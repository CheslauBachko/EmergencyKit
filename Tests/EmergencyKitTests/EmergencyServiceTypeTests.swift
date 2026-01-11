import Testing
import Foundation
@testable import EmergencyKit

@Suite("EmergencyServiceType Tests")
struct EmergencyServiceTypeTests {
    
    @Test("Standard types should decode correctly")
    func standardTypeDecoding() throws {
        let types: [EmergencyServiceType] = [
            .police, .ambulance, .fire,
            .unspecified, .mountainRescue, .marineGuard
        ]
        
        for type in types {
            #expect(type.isStandard)
            #expect(!type.isCustom)
        }
    }
    
    @Test("Custom types should work correctly")
    func customTypes() {
        let gasService = EmergencyServiceType.custom("gasService")
        let childHotline = EmergencyServiceType.custom("childHotline")
        
        #expect(gasService.isCustom)
        #expect(!gasService.isStandard)
        #expect(gasService.rawValue == "gasService")
        
        #expect(childHotline.isCustom)
        #expect(childHotline.rawValue == "childHotline")
    }
    
    @Test("Init from raw value should map correctly")
    func rawValueInit() {
        let police = EmergencyServiceType(rawValue: "police")
        #expect(police == .police)
        #expect(police.isStandard)
        
        let custom = EmergencyServiceType(rawValue: "unknownType")
        #expect(custom == .custom("unknownType"))
        #expect(custom.isCustom)
    }
    
    @Test("Custom types should be equatable")
    func customTypeEquality() {
        let type1 = EmergencyServiceType.custom("test")
        let type2 = EmergencyServiceType.custom("test")
        let type3 = EmergencyServiceType.custom("other")
        
        #expect(type1 == type2)
        #expect(type1 != type3)
    }
    
    @Test("JSON decoding with custom types")
    func jsonDecoding() throws {
        let json = """
        {
            "iso": "TEST",
            "services": [
                {
                    "number": "123",
                    "types": ["police", "gasService", "ambulance"]
                }
            ],
            "fallbackServiceNumber": "112"
        }
        """
        
        let data = Data(json.utf8)
        let country = try JSONDecoder().decode(Country.self, from: data)
        
        #expect(country.services.count == 1)
        #expect(country.services[0].types.count == 3)
        #expect(country.services[0].types[0] == .police)
        #expect(country.services[0].types[1] == .custom("gasService"))
        #expect(country.services[0].types[2] == .ambulance)
    }
    
    @Test("JSON encoding with custom types")
    func jsonEncoding() throws {
        let service = EmergencyService(
            number: "123",
            types: [.police, .custom("gasService"), .ambulance]
        )
        
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        let data = try encoder.encode(service)
        let json = String(data: data, encoding: .utf8)
        
        #expect(json?.contains("police") == true)
        #expect(json?.contains("gasService") == true)
        #expect(json?.contains("ambulance") == true)
    }
}

