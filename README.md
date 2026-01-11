# EmergencyKit

A Swift library for working with emergency service numbers worldwide.

## Features

- 🌍 Emergency numbers for different countries
- 🚨 Support for various service types (police, ambulance, fire, mountain rescue, etc.)
- 📱 Automatic user country detection
- 🔌 Flexible data source system
- ☎️ Direct call URLs

## Installation

### Swift Package Manager

```swift
dependencies: [
    .package(url: "https://github.com/CheslauBachko/EmergencyKit.git", from: "1.0.0")
]
```

## Usage

### Basic Usage

```swift
import EmergencyKit

let provider = EmergencyNumberProvider()

// Get services for current country
let country = try provider.getCurrentCountryServices()
print(country.universalNumber) // "112", "911", etc.

// Find a specific service
if let ambulance = try provider.getService(for: .ambulance) {
    print(ambulance.number) // "103"
    
    // Make a call
    if let url = ambulance.callURL {
        UIApplication.shared.open(url)
    }
}
```

### Search by Country

```swift
// Get services for a specific country
let usa = try provider.getServices(for: "US")
let police = usa.service(for: .police)

// List all available countries
let countries = try provider.availableCountries()
```

### Service Types

```swift
.police          // Police
.ambulance       // Ambulance
.fire            // Fire department
.mountainRescue  // Mountain rescue
.marineGuard     // Coast guard
.unspecified     // Universal number
.custom("name")  // Custom type
```

### Working with Geolocation

```swift
import CoreLocation
import EmergencyKit

class EmergencyLocationManager: NSObject, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()
    private let provider = EmergencyNumberProvider()
    private let geocoder = CLGeocoder()
    
    func setupEmergencyServices() {
        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()
        locationManager.requestLocation()
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else { return }
        
        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, error in
            guard let countryCode = placemarks?.first?.isoCountryCode else { return }
            
            do {
                let country = try self?.provider.getServices(for: countryCode)
                
                // Show emergency numbers for current country
                if let emergencyNumber = country?.universalNumber {
                    print("Emergency number in \(countryCode): \(emergencyNumber)")
                }
                
                // Get localized country name
                let localizedName = Locale.current.localizedString(forRegionCode: countryCode)
                print("You are in: \(localizedName ?? countryCode)")
                
            } catch {
                print("Error loading services: \(error)")
            }
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error: \(error)")
    }
}
```

### Country Name Localization

```swift
// Get localized country name by ISO code
func getLocalizedCountryName(iso: String) -> String {
    Locale.current.localizedString(forRegionCode: iso) ?? iso
}

// Examples
print(getLocalizedCountryName(iso: "US"))  // "United States"
print(getLocalizedCountryName(iso: "DE"))  // "Germany"
print(getLocalizedCountryName(iso: "JP"))  // "Japan"

// Usage with EmergencyKit
let provider = EmergencyNumberProvider()
let countries = try provider.availableCountries()

for country in countries {
    let name = getLocalizedCountryName(iso: country.iso)
    print("\(name): \(country.universalNumber ?? "no universal number")")
}
```

### Custom Data Sources

```swift
// In-memory JSON
let inMemorySource = InMemoryEmergencyDataSource(countries: myCountries)
let provider = EmergencyNumberProvider(dataSource: inMemorySource)

// Composite source (multiple sources with priorities)
let composite = CompositeEmergencyDataSource(sources: [
    customSource,
    BundleEmergencyDataSource()
])
let provider = EmergencyNumberProvider(dataSource: composite)
```

## Requirements

- iOS 12.0+
- macOS 13.0+

## License

MIT

## Author

Cheslau Bachko
