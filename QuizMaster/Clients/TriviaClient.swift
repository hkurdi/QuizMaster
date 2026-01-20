//
//  TriviaClient.swift
//  QuizMaster
//
//  Created by HLK on 1/20/26.
//

import ComposableArchitecture
import Foundation

@DependencyClient
struct TriviaClient {
    var fetchQuestions: (QuizCategory, QuizDifficulty, Int) async throws -> [TriviaQuestion]
}

extension TriviaClient: DependencyKey {
    static let liveValue = Self(
        fetchQuestions: { category, difficulty, amount in
            var components = URLComponents(string: "https://opentdb.com/api.php")!
            components.queryItems = [
                URLQueryItem(name: "amount", value: "\(amount)"),
                URLQueryItem(name: "category", value: category.apiValue),
                URLQueryItem(name: "difficulty", value: difficulty.apiValue),
                URLQueryItem(name: "type", value: "multiple")
            ]
            
            guard let url = components.url else {
                throw URLError(.badURL)
            }
            
            print("🌐 Fetching from: \(url.absoluteString)")
            
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw URLError(.badServerResponse)
            }
            
            print("📡 Response code: \(httpResponse.statusCode)")
            
            // Print raw JSON for debugging
            if let jsonString = String(data: data, encoding: .utf8) {
                print("📦 Raw JSON: \(jsonString)")
            }
            
            let decoder = JSONDecoder()
            let triviaResponse = try decoder.decode(TriviaResponse.self, from: data)
            
            // Check response code from API
            guard triviaResponse.responseCode == 0 else {
                print("❌ API Error Code: \(triviaResponse.responseCode)")
                throw TriviaAPIError.apiError(code: triviaResponse.responseCode)
            }
            
            print("✅ Successfully fetched \(triviaResponse.results.count) questions")
            return triviaResponse.results
        }
    )
}

enum TriviaAPIError: Error, LocalizedError {
    case apiError(code: Int)
    
    var errorDescription: String? {
        switch self {
        case .apiError(let code):
            switch code {
            case 1: return "Not enough questions in database"
            case 2: return "Invalid parameter"
            case 3: return "Token not found"
            case 4: return "Token empty"
            default: return "Unknown API error: \(code)"
            }
        }
    }
}

extension DependencyValues {
    var triviaClient: TriviaClient {
        get { self[TriviaClient.self] }
        set { self[TriviaClient.self] = newValue }
    }
}
