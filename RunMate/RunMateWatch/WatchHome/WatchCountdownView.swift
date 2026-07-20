//
//  CountdownView.swift
//  RunMateWatch
//

import SwiftUI

struct WatchCountdownView: View {
    @State private var count = 3
    var onFinished: () -> Void = {}

    var body: some View {
        Text("\(count)")
            .font(.system(size: 120, weight: .semibold))
            .italic()
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .task {
                while count > 1 {
                    try? await Task.sleep(nanoseconds: 1_000_000_000)
                    count -= 1
                }
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                onFinished()
            }
    }
}

#Preview {
    WatchCountdownView()
}
