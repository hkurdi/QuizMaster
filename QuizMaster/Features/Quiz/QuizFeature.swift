//
//  QuizFeature.swift
//  QuizMaster
//
//  Created by HLK on 1/20/26.
//

import ComposableArchitecture
import Foundation

@Reducer
struct QuizFeature {
    @ObservableState
    struct State: Equatable {
        let category: QuizCategory
        let difficulty: QuizDifficulty
        var questions: [TriviaQuestion] = []
        var currentQuestionIndex = 0
        var score = 0
        var timeRemaining = 15
        var selectedAnswer: String?
        var isLoading = false
        var showResult = false
        var isQuizComplete = false
        
        var currentQuestion: TriviaQuestion? {
            questions.indices.contains(currentQuestionIndex) ? questions[currentQuestionIndex] : nil
        }
        
        var progress: Double {
            guard !questions.isEmpty else { return 0 }
            return Double(currentQuestionIndex) / Double(questions.count)
        }
    }
    
    enum Action {
        case onAppear
        case questionsResponse(Result<[TriviaQuestion], Error>)
        case answerSelected(String)
        case timerTicked
        case nextQuestion
        case dismissQuiz
    }
    
    @Dependency(\.triviaClient) var triviaClient
    @Dependency(\.dismiss) var dismiss
    @Dependency(\.continuousClock) var clock
    
    enum CancelID { case timer }
    
    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                print("🚀 QuizFeature: onAppear received!")
                print("   - Current state.isLoading: \(state.isLoading)")
                state.isLoading = true
                print("   - Set state.isLoading to true")
                return .run { [category = state.category, difficulty = state.difficulty] send in
                    print("🎯 Starting async work to fetch questions")
                    print("   - Category: \(category.rawValue)")
                    print("   - Difficulty: \(difficulty.rawValue)")
                    await send(.questionsResponse(
                        Result { try await triviaClient.fetchQuestions(category, difficulty, 10) }
                    ))
                }
                
            case let .questionsResponse(.success(questions)):
                print("✅ Questions received successfully!")
                print("   - Count: \(questions.count)")
                state.isLoading = false
                state.questions = questions
                return startTimer()
                
            case let .questionsResponse(.failure(error)):
                print("❌ Questions fetch failed!")
                print("   - Error: \(error.localizedDescription)")
                state.isLoading = false
                return .none
                
            case let .answerSelected(answer):
                guard state.selectedAnswer == nil else { return .none }
                
                print("📝 Answer selected: \(answer)")
                state.selectedAnswer = answer
                state.showResult = true
                
                if let currentQuestion = state.currentQuestion,
                   answer == currentQuestion.correctAnswer {
                    state.score += 1
                    print("✅ Correct! Score: \(state.score)")
                } else {
                    print("❌ Wrong answer")
                }
                
                return .run { send in
                    try await Task.sleep(for: .seconds(2))
                    await send(.nextQuestion)
                }
                .cancellable(id: CancelID.timer, cancelInFlight: true)
                
            case .timerTicked:
                guard state.selectedAnswer == nil else { return .none }
                
                if state.timeRemaining > 0 {
                    state.timeRemaining -= 1
                    return .none
                } else {
                    // Time's up!
                    print("⏰ Time's up!")
                    state.showResult = true
                    return .run { send in
                        try await Task.sleep(for: .seconds(2))
                        await send(.nextQuestion)
                    }
                    .cancellable(id: CancelID.timer, cancelInFlight: true)
                }
                
            case .nextQuestion:
                print("➡️ Moving to next question")
                state.showResult = false
                state.selectedAnswer = nil
                state.timeRemaining = 15
                
                if state.currentQuestionIndex < state.questions.count - 1 {
                    state.currentQuestionIndex += 1
                    print("   - Question \(state.currentQuestionIndex + 1) of \(state.questions.count)")
                    return startTimer()
                } else {
                    print("🎉 Quiz complete! Final score: \(state.score)/\(state.questions.count)")
                    state.isQuizComplete = true
                    return .cancel(id: CancelID.timer)
                }
                
            case .dismissQuiz:
                print("👋 Dismissing quiz")
                return .run { _ in
                    await dismiss()
                }
            }
        }
    }
    
    private func startTimer() -> Effect<Action> {
        .run { send in
            for await _ in clock.timer(interval: .seconds(1)) {
                await send(.timerTicked)
            }
        }
        .cancellable(id: CancelID.timer, cancelInFlight: true)
    }
}
