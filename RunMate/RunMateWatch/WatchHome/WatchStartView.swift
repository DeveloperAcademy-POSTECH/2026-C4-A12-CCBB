//
//  StartView.swift
//  RunMateWatch
//

import SwiftUI

struct WatchStartView: View {
    private enum Screen {
        case start, countdown, running, finished
    }

    @State private var screen: Screen = .start
    @StateObject private var viewModel = WatchRunningViewModel()

    // 현재 거리 기준 체크포인트 배경 - 시작/카운트다운/러닝/기록 화면 전체에 공통 적용
    private var currentCheckpoint: Checkpoint {
        Checkpoint.currentLocation(totalDistanceKM: viewModel.totalDistanceKMForCheckpoint)
    }

    var body: some View {
        ZStack {
            Image(currentCheckpoint.bgImageName)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            switch screen {
            case .finished:
                WatchrecordView(viewModel: viewModel) {
                    screen = .start
                }
            case .running:
                WatchRunningView(viewModel: viewModel) {
                    screen = .finished
                }
            case .countdown:
                WatchCountdownView {
                    screen = .running
                }
            case .start:
                 Button {
                    viewModel.requestAuthorization()
                    screen = .countdown
                } label: {
                    Text("START")
                        .font(.system(size: 27, weight: .bold))
                        .italic()
                        .foregroundStyle(.white)
                        .frame(width: 107, height: 107)
                        .background(
                            Circle()
//                            .fill(Color.clear)
                                .background(.ultraThinMaterial)
                                .overlay(
                                    Circle()
                                        .fill(Color.white.opacity(0.1))
                                )
                        )
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.2), lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("러닝 시작")
                .accessibilityHint("탭하면 카운트다운 후 러닝이 시작됩니다")
                .handGestureShortcut(.primaryAction) // 검지+엄지 더블탭 제스처로 이 버튼 실행
            }
        }
        // 폰에서 러닝 종료 신호가 오면(달리는 중/일시정지 중이었을 때) 워치도 기록 화면으로 전환
        .onChange(of: viewModel.didReceiveStopFromPhone) { _, receivedStop in
            guard receivedStop else { return }
            screen = .finished
            viewModel.didReceiveStopFromPhone = false
        }
    }
}

#Preview {
    WatchStartView()
}
