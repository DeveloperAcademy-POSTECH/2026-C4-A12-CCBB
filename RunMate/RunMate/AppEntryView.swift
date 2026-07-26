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
    @State private var isSplashFinished = false
    
    private let cloudManager = CloudKitManager()
    
    var body: some View {
        Group {
            if !isSplashFinished {
                SplashView(isFinished: $isSplashFinished)
                
            } else if currentUserID.isEmpty {
                // 2단계: 스플래시는 끝났는데 로그인이 안 되어 있다면 닉네임 설정 화면으로
                NamebuildView()
                
            } else if let userBinding = Binding($user) {
                if userBinding.wrappedValue.roomID == nil {
                    NoFriendHomeView(user: userBinding)
                    
                } else if let friend {
                    HomeView(
                        user: userBinding,
                        friend: friend,
                        checkpoint: Checkpoint.currentLocation(totalDistanceKM: userBinding.wrappedValue.totalDistanceKM + friend.totalDistanceKM)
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
            await loadData()
            
            //데이터 로딩 후, 나와 친구의 데이터 변경을 감지하기 위해 구독 - push기능?
            if !currentUserID.isEmpty {
                await cloudManager.subscribeToUserData(userID: currentUserID)
            }
            if let friendID = friend?.id {
                await cloudManager.subscribeToUserData(userID: friendID)
            }
        }
        //AppDelegate가 날린 방송을 들으면 새로고침
        .onReceive(NotificationCenter.default.publisher(for: .userDataUpdated)) { _ in
            Task {
                print("🔄 푸시 알림 감지! 데이터를 다시 불러옵니다.")
                await loadData()
            }
        }
        .onChange(of: user?.roomID) { oldValue, newValue in
            //roomID가 새로 생겼는데, 아직 친구 정보가 없는 경우
            if newValue != nil && friend == nil {
                Task {
                    await loadData() //친구 정보를 포함해서 전체 데이터를 싹 다 다시 불러옴
                    
                    //뒤늦게 친구가 생겼을 때, 그 친구의 데이터도 구독 리스트에 추가
                    if let friendID = friend?.id {
                        await cloudManager.subscribeToUserData(userID: friendID)
                    }
                }
            }
        }
    }
    
    // MARK: - Methods
    
    private func loadData() async {
        print("🔄 loadData")
        guard !currentUserID.isEmpty else {
            user = nil
            friend = nil
            return
        }
        
        do {
            var loadedUser = try await cloudManager.fetchUser(userID: currentUserID)
            
            // 앱을 방금 막 켰는데 러닝 중(true)이라고 되어 있다면? (비정상 강제 종료되었던 것)
            if loadedUser.isRunning {
                print("⚠️ 비정상 종료 감지! 러닝 상태를 초기화합니다.")
                loadedUser.isRunning = false
                loadedUser.liveDistanceKM = 0.0
                
                // 클라우드 서버의 내 상태도 정상으로 덮어씌워 줌 (이때 친구 폰으로 푸시가 가서 친구 화면도 꺼짐!)
                Task {
                    try? await cloudManager.saveUser(loadedUser)
                }
            }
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
