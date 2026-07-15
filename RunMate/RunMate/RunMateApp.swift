//
//  RunMateApp.swift
//  RunMate
//
//  Created by Jeongbin on 7/13/26.
//

import SwiftUI

@main
struct RunMateApp: App {
    @State private var showSplash = true

    var body: some Scene {
        WindowGroup {
            if showSplash {
                SplashView()
                    .task {
                        try? await Task.sleep(nanoseconds: 2_000_000_000)
                        showSplash = false
                    }
            } else {
                NamebuildView()
            }
        }
    }
}
