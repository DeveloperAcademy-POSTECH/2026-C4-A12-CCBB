//
//  StartView.swift
//  RunMateWatch
//

import SwiftUI

struct WatchStartView: View {
    private enum Screen {
        case start, countdown, running
    }

    @State private var screen: Screen = .start
    @StateObject private var viewModel = WatchRunningViewModel()

    private var isPreview: Bool {
        ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1"
    }

    var body: some View {
        ZStack {
            if isPreview {
                Image("SEOUL")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            }

            switch screen {
            case .running:
                WatchrunningView(viewModel: viewModel)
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
            }
        }
    }
}

#Preview {
    WatchStartView()
}
