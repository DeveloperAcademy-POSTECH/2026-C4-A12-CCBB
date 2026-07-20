//
//  AppEntryView.swift
//  RunMate
//
//  Created by Jeongbin on 7/16/26.
//

import SwiftUI

struct AppEntryView: View {
    @AppStorage("currentUserID") private var currentUserID = ""

    @State private var user: UserData?
    @State private var errorMessage: String?

    private let cloudManager = CloudKitManager()

    var body: some View {
        Group {
            if currentUserID.isEmpty {
                SplashView  () // 가입 전

            } else if let userBinding = Binding($user) {
                NoFriendHomeView(user: userBinding)
            

            } else if let errorMessage {
                Text(errorMessage)

            } else {
                ProgressView("유저 정보를 불러오는 중...")
            }
        }
        .task(id: currentUserID) {
            guard !currentUserID.isEmpty else {
                user = nil
                return
            }

            do {
                user = try await cloudManager.fetchUser(
                    userID: currentUserID
                )
            } catch {
                errorMessage = "유저 정보를 불러오지 못했어요."
                print(error)
            }
        }
    }
}
