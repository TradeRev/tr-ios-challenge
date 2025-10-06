//
//  MovieBrowserApp.swift
//  MovieBrowser
//
//  Created by Peng Wu on 2025-10-06.
//

import SwiftUI

@main
struct MovieBrowserApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            MovieListView(persistence: persistenceController)
        }
    }
}
