//
//  HomeView.swift
//  QuizMaster
//
//  Created by HLK on 1/20/26.
//

import SwiftUI
import ComposableArchitecture

struct HomeView: View {
    @Bindable var store: StoreOf<HomeFeature>
    
    var body: some View {
        WithPerceptionTracking {
            NavigationStack {
                VStack(spacing: 30) {
                    // Header
                    VStack(spacing: 8) {
                        Text("🧠")
                            .font(.system(size: 80))
                        Text("QuizMaster")
                            .font(.largeTitle.bold())
                            .foregroundStyle(.primary)
                        Text("Test your knowledge!")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 40)
                    
                    Spacer()
                    
                    // Category Selection
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Choose Category")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(QuizCategory.allCases) { category in
                                    CategoryButton(
                                        category: category,
                                        isSelected: store.selectedCategory == category
                                    ) {
                                        store.send(.categorySelected(category))
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    // Difficulty Selection
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Choose Difficulty")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                        
                        HStack(spacing: 12) {
                            ForEach(QuizDifficulty.allCases, id: \.self) { difficulty in
                                DifficultyButton(
                                    difficulty: difficulty,
                                    isSelected: store.selectedDifficulty == difficulty
                                ) {
                                    store.send(.difficultySelected(difficulty))
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    Spacer()
                    
                    // Start Button
                    Button {
                        store.send(.startQuizTapped)
                    } label: {
                        Text("Start Quiz")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 40)
                }
                .navigationTitle("")
                .fullScreenCover(
                    item: $store.scope(state: \.quiz, action: \.quiz)
                ) { quizStore in
                    QuizView(store: quizStore)
                }
            }
        }
    }
}

// MARK: - Category Button
struct CategoryButton: View {
    let category: QuizCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(emoji(for: category))
                    .font(.largeTitle)
                Text(category.rawValue)
                    .font(.caption)
                    .foregroundStyle(isSelected ? .white : .primary)
            }
            .frame(width: 100, height: 100)
            .background(isSelected ? Color.blue : Color.gray.opacity(0.2))
            .cornerRadius(12)
        }
    }
    
    func emoji(for category: QuizCategory) -> String {
        switch category {
        case .general: return "📚"
        case .science: return "🔬"
        case .computers: return "💻"
        case .movies: return "🎬"
        case .music: return "🎵"
        case .sports: return "⚽"
        }
    }
}

// MARK: - Difficulty Button
struct DifficultyButton: View {
    let difficulty: QuizDifficulty
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(difficulty.rawValue)
                .font(.subheadline.bold())
                .foregroundStyle(isSelected ? .white : .primary)
                .frame(maxWidth: .infinity)
                .padding()
                .background(isSelected ? color(for: difficulty) : Color.gray.opacity(0.2))
                .cornerRadius(8)
        }
    }
    
    func color(for difficulty: QuizDifficulty) -> Color {
        switch difficulty {
        case .easy: return .green
        case .medium: return .orange
        case .hard: return .red
        }
    }
}
