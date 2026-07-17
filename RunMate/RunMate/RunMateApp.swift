//
//  RunMateApp.swift
//  RunMate
//
//  Created by Jeongbin on 7/13/26.
//

import SwiftUI

@main
struct RunMateApp: App {
    var body: some Scene {
        WindowGroup {
            AppEntryView()
            // 나중에 실제 값으로 변경 필요 - 테스트하려고 넣었습니다
           //CheckpointAchievementView(isPresented: .constant(true), locationName: "수원")
        }
    }
}
