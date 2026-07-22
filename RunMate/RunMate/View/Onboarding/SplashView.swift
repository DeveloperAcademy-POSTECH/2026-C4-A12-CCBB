//
//  SplashView.swift
//  RunMate
//

import SwiftUI

struct SplashView: View {
    @State private var showNamebuild = false

    var body: some View {
        if showNamebuild {
            NamebuildView()
        } else {
            ZStack {
                Color(hex: 0x121212).ignoresSafeArea()
//                Text("RUNMATE")
//                    .bold()
//                    .font(.largeTitle)
//                    .foregroundStyle(.white)
                Image("PacePort")
            }
            //2초뒤에 NamebuildView로 전환
            .task {
                try? await Task.sleep(for: .seconds(3))
                showNamebuild = true
            }
        }
    }
}

#Preview {
    SplashView()
}
