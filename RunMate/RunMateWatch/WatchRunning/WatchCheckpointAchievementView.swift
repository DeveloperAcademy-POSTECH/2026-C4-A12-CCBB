//
//  WatchCheckpointAchievementView.swift
//  RunMateWatch
//

import SwiftUI
import WatchKit

struct WatchCheckpointAchievementView: View {
    let checkpoint: Checkpoint
    var onConfirm: () -> Void
    
    var body: some View {
        ZStack {
            Image(checkpoint.bgImageName)
                .scaledToFill()
                .ignoresSafeArea()
                .blur(radius: 8)
            
            Color.black.opacity(0.18)
                .ignoresSafeArea()

            // 컨페티
            Image("confetti")
                .scaledToFit()

            VStack(spacing: 5) {
                Text("축하해요!")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(.white)
                
                Text("\(checkpoint.rawValue) 도착!")
                    .font(.system(size: 25, weight: .bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                
                Image("character_clap")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 150)
                    .padding(.top, 10)
                    .padding(.horizontal, 17)
                    .padding(.bottom, 20)
            }
            .padding(.horizontal, 14)
        }
        .onAppear {
            WKInterfaceDevice.current().play(.success)
        }
        .task {
            // 3초 뒤 자동으로 원래 러닝 화면으로 복귀
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            onConfirm()
        }
    }
}
#Preview {
    WatchCheckpointAchievementView(checkpoint: .sahara, onConfirm: {})
}
