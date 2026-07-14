//
//  ContentView.swift
//  RunMate
//
//  Created by Jeongbin on 7/13/26.
//

import SwiftUI

struct ContentView: View {
    @State private var isActive = false

    var body: some View {
        if isActive {
            NamebuildView()
        } else {
            SplashView()
                .task {
                    try? await Task.sleep(nanoseconds: 3_000_000_000)
                    withAnimation {
                        isActive = true
                    }
                }
        }
    }
}

#Preview {
    ContentView()
}
