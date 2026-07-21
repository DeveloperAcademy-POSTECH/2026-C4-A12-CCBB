//
//  AppEntryView.swift
//  RunMate
//
//  Created by Jeongbin on 7/16/26.
//

import SwiftUI
import Combine

struct AppEntryView: View {
    @AppStorage("currentUserID") private var currentUserID = ""
    
    @State private var user: UserData?
    @State private var errorMessage: String?
    @State private var friend: UserData?
    
    // 💡 1. 3초마다 작동하는 타이머 (폴링용)
    private let timer = Timer.publish(every: 3, on: .main, in: .common).autoconnect()
    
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
                        friend: friend,
                        checkpoint: Checkpoint.currentLocation(totalDistanceKM: userBinding.wrappedValue.totalDistanceKM + friend.totalDistanceKM),
                        viewModel: PhoneRunningViewModel(),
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
            // 💡 2. 초기 데이터 로딩 (아래 함수로 분리함)
            await loadData()
        }
        // 💡 3. 타이머가 울릴 때마다 초대받았는지 확인
        .onReceive(timer) { _ in
            checkIfInvited()
        }
        .onChange(of: user?.roomID) { oldValue, newValue in
            // roomID가 새로 생겼는데, 아직 친구 정보가 없다면?
            if newValue != nil && friend == nil {
                Task {
                    await loadData() // 친구 정보를 포함해서 전체 데이터를 싹 다 다시 불러옴!
                }
            }
        }
    }
    
    // MARK: - Methods
    
    // 기존 .task 블록 안에 있던 전체 로직을 재사용하기 위해 묶어둔 함수
    private func loadData() async {
        guard !currentUserID.isEmpty else {
            user = nil
            friend = nil
            return
        }
        
        //        user = nil
        //        friend = nil
        //        errorMessage = nil
        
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
    
    // 💡 4. 백그라운드에서 나에게 roomID가 생겼는지 몰래 확인하는 함수
    private func checkIfInvited() {
        // 내가 로그인되어 있고 & 내 정보가 로드되었고 & 아직 방이 없을 때만 작동
        guard !currentUserID.isEmpty, let currentUser = user, currentUser.roomID == nil else { return }
        
        Task {
            do {
                // 내 최신 정보를 서버에서 다시 가져옴
                let refreshedUser = try await cloudManager.fetchUser(userID: currentUser.id)
                
                // 어? roomID가 생겼네! (친구가 내 코드를 쳐서 방을 만듦)
                if refreshedUser.roomID != nil {
                    // 데이터 전체(방 정보 + 친구 정보)를 다시 로드 -> 완료되면 자동으로 HomeView로 전환됨!
                    await loadData()
                }
            } catch {
                print("초대 상태 확인 실패: \(error)")
            }
        }
    }
}
