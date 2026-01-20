//
//  QuizView.swift
//  QuizMaster
//
//  Created by HLK on 1/20/26.
//

import SwiftUI
import ComposableArchitecture

struct QuizView: View {
    let store: StoreOf<QuizFeature>
    
    var body: some View {
        let _ = print("🎨 QuizView body rendered")
        let _ = print("   - isLoading: \(store.isLoading)")
        let _ = print("   - isQuizComplete: \(store.isQuizComplete)")
        let _ = print("   - questions count: \(store.questions.count)")
        
        ZStack {
            if store.isLoading {
                VStack {
                    ProgressView("Loading questions...")
                        .scaleEffect(1.5)
                    Text("Getting ready...")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.top)
                }
                .onAppear {
                    print("⏳ Showing loading spinner")
                }
            } else if store.isQuizComplete {
                ResultsView(
                    score: store.score,
                    total: store.questions.count,
                    onDismiss: { store.send(.dismissQuiz) }
                )
            } else {
                QuizContentView(store: store)
            }
        }
        .onAppear {
            print("👀 QuizView onAppear - sending .onAppear action")
            store.send(.onAppear)
        }
    }
}

struct QuizContentView: View {
    let store: StoreOf<QuizFeature>
    
    var body: some View {
        VStack(spacing: 20) {
            // Header
            HStack {
                Button("Exit") {
                    store.send(.dismissQuiz)
                }
                .foregroundStyle(.red)
                
                Spacer()
                
                Text("Score: \(store.score)/\(store.questions.count)")
                    .font(.headline)
            }
            .padding()
            
            // Progress Bar
            ProgressView(value: store.progress)
                .tint(.blue)
                .padding(.horizontal)
            
            // Timer
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.3), lineWidth: 8)
                    .frame(width: 60, height: 60)
                
                Circle()
                    .trim(from: 0, to: CGFloat(store.timeRemaining) / 15)
                    .stroke(
                        store.timeRemaining > 5 ? Color.green : Color.red,
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .frame(width: 60, height: 60)
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1), value: store.timeRemaining)
                
                Text("\(store.timeRemaining)")
                    .font(.title2.bold())
            }
            
            Spacer()
            
            // Question
            if let question = store.currentQuestion {
                VStack(spacing: 30) {
                    Text("Question \(store.currentQuestionIndex + 1)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    Text(decodeHTML(question.question))
                        .font(.title3.bold())
                        .multilineTextAlignment(.center)
                        .padding()
                    
                    // Answers
                    VStack(spacing: 12) {
                        ForEach(question.allAnswers, id: \.self) { answer in
                            AnswerButton(
                                answer: decodeHTML(answer),
                                isSelected: store.selectedAnswer == answer,
                                isCorrect: answer == question.correctAnswer,
                                showResult: store.showResult
                            ) {
                                store.send(.answerSelected(answer))
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            } else {
                Text("No question available")
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
        }
    }
    
    func decodeHTML(_ string: String) -> String {
        guard let data = string.data(using: .utf8) else { return string }
        let options: [NSAttributedString.DocumentReadingOptionKey: Any] = [
            .documentType: NSAttributedString.DocumentType.html,
            .characterEncoding: String.Encoding.utf8.rawValue
        ]
        guard let attributedString = try? NSAttributedString(data: data, options: options, documentAttributes: nil) else {
            return string
        }
        return attributedString.string
    }
}

struct AnswerButton: View {
    let answer: String
    let isSelected: Bool
    let isCorrect: Bool
    let showResult: Bool
    let action: () -> Void
    
    var backgroundColor: Color {
        if showResult {
            if isCorrect {
                return .green
            } else if isSelected {
                return .red
            }
        }
        return isSelected ? .blue.opacity(0.3) : Color.gray.opacity(0.2)
    }
    
    var body: some View {
        Button(action: action) {
            Text(answer)
                .font(.body)
                .foregroundStyle(showResult && (isCorrect || isSelected) ? .white : .primary)
                .frame(maxWidth: .infinity)
                .padding()
                .background(backgroundColor)
                .cornerRadius(12)
        }
        .disabled(showResult)
        .animation(.spring, value: showResult)
    }
}

struct ResultsView: View {
    let score: Int
    let total: Int
    let onDismiss: () -> Void
    
    var percentage: Double {
        Double(score) / Double(total) * 100
    }
    
    var emoji: String {
        switch percentage {
        case 90...100: return "🏆"
        case 70..<90: return "🎉"
        case 50..<70: return "👍"
        default: return "💪"
        }
    }
    
    var message: String {
        switch percentage {
        case 90...100: return "Perfect! You're a genius!"
        case 70..<90: return "Great job!"
        case 50..<70: return "Good effort!"
        default: return "Keep practicing!"
        }
    }
    
    var body: some View {
        VStack(spacing: 30) {
            Text(emoji)
                .font(.system(size: 100))
            
            Text(message)
                .font(.largeTitle.bold())
            
            VStack(spacing: 12) {
                Text("Your Score")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                
                Text("\(score)/\(total)")
                    .font(.system(size: 60, weight: .bold))
                    .foregroundStyle(.blue)
                
                Text("\(Int(percentage))%")
                    .font(.title)
                    .foregroundStyle(.secondary)
            }
            
            Button {
                onDismiss()
            } label: {
                Text("Play Again")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
            }
            .padding(.horizontal, 40)
        }
        .padding()
    }
}

#Preview {
    QuizView(
        store: Store(
            initialState: QuizFeature.State(
                category: .science,
                difficulty: .medium
            )
        ) {
            QuizFeature()
        }
    )
}
