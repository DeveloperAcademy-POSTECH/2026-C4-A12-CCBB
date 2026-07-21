//
//  WatchrecordView.swift
//  RunMateWatch
//

import SwiftUI

struct WatchrecordView: View {
    @ObservedObject var viewModel: WatchRunningViewModel
    var onComplete: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            Text("오늘의 기록")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.bottom, 20)

            VStack(spacing: 14) {
                statRow(label: "거리", value: String(format: "%.2fkm", viewModel.liveRunningData.distanceKM))
                statRow(label: "시간", value: viewModel.liveRunningData.durationString)
                statRow(label: "평균페이스", value: viewModel.liveRunningData.paceString)
            }
            .padding(.bottom, 13)

            Button {
                onComplete()
            } label: {
                Text("완료")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: 133, height: 40)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.clear)
                            .background(.ultraThinMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.white.opacity(0.1))
                            )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 20))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("완료") // 접근성
            .handGestureShortcut(.primaryAction) // 검지+엄지 더블탭 제스처로 이 버튼 실행
        }
    }

    private func statRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white)

            Spacer()

            Text(value)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 13)
    }
}

#Preview {
    WatchrecordView(viewModel: WatchRunningViewModel())
}
