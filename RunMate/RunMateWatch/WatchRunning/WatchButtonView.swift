//
//  WatchButtonView.swift
//  RunMateWatch
//

import SwiftUI

struct WatchButtonView: View {
    @ObservedObject var viewModel: WatchRunningViewModel

    var body: some View {
        VStack(spacing: 11) {
            Text(viewModel.liveRunningData.durationString) // 실시간 경과 시간 (mm:ss)
                .font(.system(size: 40, weight: .semibold))
                .foregroundStyle(.white)

            HStack {
                controlGroup(
                    systemName: viewModel.isPaused ? "play.fill" : "pause.fill", // 일시정지 상태면 재생 아이콘
                    label: viewModel.isPaused ? "러닝 재개" : "일시정지"
                ) {
                    if viewModel.isPaused {
                        viewModel.resumeRunning() // 타이머·HealthKit 측정 재개
                    } else {
                        viewModel.pauseRunning() // 타이머·HealthKit 측정 중단
                    }
                }

                Spacer()

                controlGroup(systemName: "stop.fill", label: "러닝 종료") {
                    // 종료 액션 미연결
                }
            }
            .padding(.horizontal, 29)
        }
    }

    // 버튼 + 아래 라벨 묶음
    private func controlGroup(systemName: String, label: String, action: @escaping () -> Void) -> some View {
        VStack(spacing: 11) {
            controlButton(systemName: systemName, action: action)

            Text(label)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.white)
        }
    }

    // 원형 글래스 버튼 (일시정지/재개, 종료 공통 스타일)
    private func controlButton(systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 54, height: 54)
                .background(
                    Circle()
                        .background(.ultraThinMaterial)
                        .overlay(
                            Circle()
                                .fill(Color.white.opacity(0.1))
                        )
                )
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    WatchButtonView(viewModel: WatchRunningViewModel())
}
