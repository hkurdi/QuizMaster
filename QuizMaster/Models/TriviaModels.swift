//
//  TrivialModels.swift
//  QuizMaster
//
//  Created by HLK on 1/20/26.
//

import Foundation

struct TriviaQuestion: Codable, Equatable, Identifiable {
    let id = UUID()
    let category: String
    let type: String
    let difficulty: String
    let question: String
    let correctAnswer: String
    let incorrectAnswers: [String]
    
    enum CodingKeys: String, CodingKey {
        case category, type, difficulty, question
        case correctAnswer = "correct_answer"
        case incorrectAnswers = "incorrect_answers"
    }
    
    var allAnswers: [String] {
        (incorrectAnswers + [correctAnswer]).shuffled()
    }
}

struct TriviaResponse: Codable {
    let responseCode: Int
    let results: [TriviaQuestion]
    
    enum CodingKeys: String, CodingKey {
        case responseCode = "response_code"
        case results
    }
}

enum QuizDifficulty: String, CaseIterable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"
    
    var apiValue: String {
        rawValue.lowercased()
    }
}

enum QuizCategory: String, CaseIterable, Identifiable {
    case general = "General Knowledge"
    case science = "Science & Nature"
    case computers = "Computers"
    case movies = "Movies"
    case music = "Music"
    case sports = "Sports"
    
    var id: String { rawValue }
    
    var apiValue: String {
        switch self {
        case .general: return "9"
        case .science: return "17"
        case .computers: return "18"
        case .movies: return "11"
        case .music: return "12"
        case .sports: return "21"
        }
    }
}
