//
//  WatchrunningView.swift
//  RunMateWatch
//

import SwiftUI

struct WatchrunningView: View {
    @ObservedObject var viewModel: WatchRunningViewModel
    var onFinished: () -> Void = {}

    var body: some View {
        TabView {
            distanceView

            WatchButtonView(viewModel: viewModel, onFinished: onFinished)
        }
        .tabViewStyle(.page)
        .ignoresSafeArea()
    }

    private var distanceView: some View {
        VStack {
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

            Image("character_mockup")
                .resizable()
                .frame(width: 71, height: 101)
                .padding(.top, 3)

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
    WatchrunningView(viewModel: WatchRunningViewModel())
}
