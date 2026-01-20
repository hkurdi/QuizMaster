//
//  QuizMasterApp.swift
//  QuizMaster
//
//  Created by HLK on 1/20/26.
//

import SwiftUI
import ComposableArchitecture

@main
struct QuizMasterApp: App {
    var body: some Scene {
        WindowGroup {
            HomeView(
                store: Store(initialState: HomeFeature.State()) {
                    HomeFeature()
                }
            )
        }
    }
}
