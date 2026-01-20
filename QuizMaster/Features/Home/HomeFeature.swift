//
//  HomeFeature.swift
//  QuizMaster
//
//  Created by HLK on 1/20/26.
//

import ComposableArchitecture
import Foundation

@Reducer
struct HomeFeature {
    @ObservableState
    struct State: Equatable {
        var selectedCategory: QuizCategory = .general
        var selectedDifficulty: QuizDifficulty = .medium
        @Presents var quiz: QuizFeature.State?
    }
    
    enum Action {
        case categorySelected(QuizCategory)
        case difficultySelected(QuizDifficulty)
        case startQuizTapped
        case quiz(PresentationAction<QuizFeature.Action>)
    }
    
    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case let .categorySelected(category):
                state.selectedCategory = category
                return .none
                
            case let .difficultySelected(difficulty):
                state.selectedDifficulty = difficulty
                return .none
                
            case .startQuizTapped:
                print("▶️ Start Quiz Tapped!")
                print("📍 Category: \(state.selectedCategory.rawValue)")
                print("📍 Difficulty: \(state.selectedDifficulty.rawValue)")
                state.quiz = QuizFeature.State(
                    category: state.selectedCategory,
                    difficulty: state.selectedDifficulty
                )
                print("✅ Quiz state created: \(state.quiz != nil)")
                return .none
                
            case .quiz:
                return .none
            }
        }
        .ifLet(\.$quiz, action: \.quiz) {
            QuizFeature()
        }
    }
}
