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
    
    @State private var friend: UserData?
    
    private let cloudManager = CloudKitManager()
    
    var body: some View {
        Group {
            if currentUserID.isEmpty {
                SplashView()
                
            } else if let userBinding = Binding($user) {
                if userBinding.wrappedValue.roomID == nil {
                    NoFriendHomeView(user: userBinding)
                    
                } else if let friend {
                    HomeView(
                        user: userBinding,
                        friend: friend
                    )
                    
                } else {
                    ProgressView("친구 정보를 불러오는 중...")
                }
                
            } else if let errorMessage {
                Text(errorMessage)
                
            } else {
                ProgressView("유저 정보를 불러오는 중...")
            }
        }
        .task(id: currentUserID) {
            guard !currentUserID.isEmpty else {
                user = nil
                friend = nil
                return
            }

            user = nil
            friend = nil
            errorMessage = nil

            do {
                let loadedUser = try await cloudManager.fetchUser(
                    userID: currentUserID
                )

                let loadedFriend: UserData?

                if let roomID = loadedUser.roomID {
                    let room = try await cloudManager.fetchRoom(roomID: roomID)

                    let friendID: String

                    if room.hostUserID == loadedUser.id {
                        guard let id = room.friendUserID else {
                            throw CloudKitError.invalidRoomRecord
                        }
                        friendID = id

                    } else if room.friendUserID == loadedUser.id {
                        friendID = room.hostUserID

                    } else {
                        throw CloudKitError.invalidRoomRecord
                    }

                    loadedFriend = try await cloudManager.fetchUser(
                        userID: friendID
                    )

                } else {
                    loadedFriend = nil
                }

                user = loadedUser
                friend = loadedFriend

            } catch {
                errorMessage = "유저 정보를 불러오지 못했어요."
                print(error)
            }
        }
    }
}
