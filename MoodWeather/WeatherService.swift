import Alamofire
import Foundation

struct WeatherResponse: Sendable, Decodable {
    struct Weather: Sendable, Decodable {
        let main: String
        let icon: String
    }
    struct Main: Sendable, Decodable {
        let temp: Double
    }
    struct Sys: Sendable, Decodable {
        let country: String?
    }
    let name: String
    let weather: [Weather]
    let main: Main
    let sys: Sys?

    private enum CodingKeys: String, CodingKey {
        case name
        case weather
        case main
        case sys
    }

    // Opt out of the target's default @MainActor isolation for decoding.
    nonisolated(unsafe) init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        name = try container.decode(String.self, forKey: .name)
        weather = try container.decode([Weather].self, forKey: .weather)
        main = try container.decode(Main.self, forKey: .main)
        sys = try container.decodeIfPresent(Sys.self, forKey: .sys)
    }
}

protocol WeatherServiceProtocol {
    func fetchWeather(city: String, apiKey: String?, completion: @escaping (Result<WeatherSnapshot, Error>) -> Void)
    func loadStubbedWeather() -> WeatherSnapshot?
}

final class WeatherService: WeatherServiceProtocol {
    // User-provided API key fallback for convenience; prefer setting OPENWEATHER_KEY env.
    private let fallbackApiKey = "fe77a24a2d1d48a94a1bb98744678469"

    func fetchWeather(city: String, apiKey: String?, completion: @escaping (Result<WeatherSnapshot, Error>) -> Void) {
        let resolvedKey = (apiKey?.isEmpty == false) ? apiKey! : fallbackApiKey
        guard !resolvedKey.isEmpty else {
            completion(.failure(NSError(domain: "WeatherService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Missing API key"])))
            return
        }
        let encoded = city.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? city
        let urlString = "https://api.openweathermap.org/data/2.5/weather?q=\(encoded)&units=metric&appid=\(resolvedKey)"
        AF.request(urlString)
            .validate()
            .responseDecodable(of: WeatherResponse.self) { response in
                switch response.result {
                case .success(let value):
                    let first = value.weather.first
                    let snapshot = WeatherSnapshot(
                        temperature: value.main.temp,
                        condition: first?.main ?? "N/A",
                        icon: first?.icon ?? "01d",
                        city: value.name
                    )
                    completion(.success(snapshot))
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }

    func loadStubbedWeather() -> WeatherSnapshot? {
        guard let url = Bundle.main.url(forResource: "sample_weather", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode(WeatherResponse.self, from: data) else {
            return nil
        }
        let first = decoded.weather.first
        return WeatherSnapshot(
            temperature: decoded.main.temp,
            condition: first?.main ?? "N/A",
            icon: first?.icon ?? "01d",
            city: decoded.name
        )
    }
}

