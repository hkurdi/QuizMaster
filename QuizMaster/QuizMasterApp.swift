//
//  QuizMasterApp.swift
//  QuizMaster
//
//  Created by HLK on 1/20/26.
//

import SwiftUI

@main
struct QuizMasterApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
