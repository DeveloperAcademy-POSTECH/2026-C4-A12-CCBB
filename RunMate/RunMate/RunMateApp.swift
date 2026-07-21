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
            //AppEntryView()
            HomeView(user: .constant(
                UserData(
                    id: "preview-user",
                    nickname: "루크",
                    inviteCode: "#123456",
                    totalDistanceKM: 0,
                    liveDistanceKM: 0,
                    isRunning: false,
                    roomID: nil
                )
            ), friend: UserData(
                id: "preview-friend",
                nickname: "젠",
                inviteCode: "#654321",
                totalDistanceKM: 13.27,
                liveDistanceKM: 0,
                isRunning: false,
                roomID: "preview-room"
            ),viewModel: PhoneRunningViewModel()
            )
        }
    }
}
