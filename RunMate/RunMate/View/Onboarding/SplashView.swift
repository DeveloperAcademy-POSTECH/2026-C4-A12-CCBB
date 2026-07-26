//
//  SplashView.swift
//  RunMate
//

import SwiftUI

struct SplashView: View {
    @Binding var isFinished: Bool

    var body: some View {
        ZStack {
            Color(hex: 0x121212).ignoresSafeArea()
            Image("PacePort")
        }
        .task {
            // 3초 동안 스플래시 유지
            try? await Task.sleep(for: .seconds(3))
            isFinished = true // 3초가 지나면 끝났다고 부모에게 알림
        }
    }
}

#Preview {
    SplashView(isFinished: .constant(false))
}
