//
//  SplashView.swift
//  RunMate
//

import SwiftUI

struct SplashView: View {
    var body: some View {
        ZStack {
            Color(hex: 0x121212).ignoresSafeArea()
            Text("RUNMATE")
                .bold()
                .font(.largeTitle)
                .foregroundStyle(.white)
        }
    }
}

#Preview {
    SplashView()
}
