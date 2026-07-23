//
//  WatchrunningView.swift
//  RunMateWatch
//

import SwiftUI

struct WatchRunningView: View {
    @ObservedObject var viewModel: WatchRunningViewModel
    var onFinished: () -> Void = {}

    var body: some View {
        ZStack {
            TabView {
                distanceView

                WatchButtonView(viewModel: viewModel, onFinished: onFinished)
            }
            .tabViewStyle(.page)
            .ignoresSafeArea()

            // 새로운 체크포인트에 도달하면 마일스톤 화면이 위로 뜸
            if let checkpoint = viewModel.milestone.activeCheckpoint {
                WatchCheckpointAchievementView(checkpoint: checkpoint) {
                    viewModel.milestone.dismiss()
                }
                .transition(.opacity)
                .zIndex(1)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: viewModel.milestone.activeCheckpoint)
    }

    private var distanceView: some View {
        VStack {
            Spacer()

            RoundedRectangle(cornerRadius: 3)
                .fill(Color.white.opacity(0.4))
                .frame(width: 155, height: 6)
                .padding(.horizontal, 16)

            HStack(spacing: 2) {
                Image(systemName: "heart.fill")
                    .font(.system(size: 8))
                    .foregroundStyle(.white)

                Text(String(format: "%.0f", viewModel.liveRunningData.heartRateBPM))
                    .font(.system(size: 10, weight: .regular))
                    .foregroundStyle(.white)
            }
            .padding(.top, 8)

            // 캐릭터
            Image("character_mockup")
                .resizable()
                .frame(width: 71, height: 101)
                .padding(.top, 3)
//            WatchLoopPlayerView(videoName: "Run_01", videoExtension: "mov")
//                        .frame(width: 100, height: 100)

            HStack(alignment: .lastTextBaseline, spacing: 3) {
                Text(String(format: "%.2f", viewModel.liveRunningData.distanceKM))
                    .font(.system(size: 24, weight: .black))
                    .foregroundStyle(.white)

                Text("km")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .padding(.top, 10)

            Spacer()
        }
    }
}

#Preview {
    WatchRunningView(viewModel: WatchRunningViewModel())
}
