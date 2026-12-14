import Foundation

protocol CountryServiceProtocol {
    var countryCodes: [String: String] { get }
}

final class CountryService: CountryServiceProtocol {
    enum Constants {
        static let allCountries: String = Loc.CustomRouting.allcountry
    }
    
    let countryCodes: [String: String] = {
        let jsonDecoder = JSONDecoder()
        if let filePath = Bundle.main.url(forResource: "country_codes", withExtension: "json"),
           let data = try? Data(contentsOf: filePath),
           let countries = try? jsonDecoder.decode([CountyCodeDTO].self, from: data) {
            return Dictionary(uniqueKeysWithValues: countries.map { ($0.code, $0.name) } )
        }
        
        return [:]
    }()
}



