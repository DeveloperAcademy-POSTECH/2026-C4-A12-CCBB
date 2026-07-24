//
//  HomeView.swift
//  RunMate
//
//  Created by Jeongbin on 7/14/26.
//

import SwiftUI

struct HomeView: View {
    @Binding var user: UserData
    let friend: UserData
    let checkpoint: Checkpoint
    
    @State private var isProfilePresented = false
    @StateObject var viewModel = PhoneRunningViewModel() // 기존 뷰모델
    @State private var isCountingDown = false   // 카운트다운 트리거용 로컬 상태
    @State private var showRecordView = false
    @State private var showDeleteFriendAlert = false
    @State private var isGlowing = false
    private let cloudManager = CloudKitManager()
    
    private var myTotalDistanceKM: Double {
        user.totalDistanceKM
    }
    
    private var friendTotalDistanceKM: Double {
        friend.totalDistanceKM
    }
    
    private var myCurrentDistance: Double {
        user.totalDistanceKM + user.liveDistanceKM
    }
    
    // 친구 확정 거리 + 친구가 현재 뛰고 있는 실시간 거리
    private var friendCurrentDistance: Double {
        friend.totalDistanceKM + friend.liveDistanceKM
    }
    
    // 화면 UI(게이지 바, 남은 거리 등)에 그릴 때 사용할 최종 합산 거리
    private var displayTotalDistance: Double {
        myCurrentDistance + friendCurrentDistance
    }
    
    private var totalDistanceKM: Double {
        myTotalDistanceKM + friendTotalDistanceKM
    }
    
    var nextLocationName: String{
        Checkpoint.nextLocation(totalDistanceKM: totalDistanceKM).rawValue
    }
    
    var nextLocationDistance: Double{
        // 💡 totalDistanceKM 대신 displayTotalDistance(실시간 합산) 사용
        Checkpoint.nextLocation(totalDistanceKM: displayTotalDistance).targetDistanceKM - displayTotalDistance
    }
    
    private func deleteFriend() async {
        
        guard let roomID = user.roomID else { return }
        
        do {
            try await cloudManager.deleteRoom(roomID: roomID)
            
            let freshUser = try await cloudManager.fetchUser(userID: user.id)
            
            user = freshUser
            user.isRunning = false
            user.liveDistanceKM = 0.0
        } catch {
            print(error)
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack{
                Image(checkpoint.bgImageName)
                    .resizable()
                    .ignoresSafeArea()
                
                VStack (spacing:0) {
                    HStack{
                        Text("\(Checkpoint.currentLocation(totalDistanceKM: totalDistanceKM).rawValue)")
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .font(.system(size: 35, weight: .semibold))
                            .foregroundColor(.white)
                        
                        
                        Spacer()
                        
                        Button {
                            showRecordView = true
                        } label: {
                            Image(systemName: "point.bottomleft.forward.to.point.topright.scurvepath")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(Color(hex:0x000000))
                                .padding(10)
                        }
                        .background(.white.opacity(0.7), in: Circle())
                        .overlay {
                            Circle()
                                .stroke(.white.opacity(0.8), lineWidth: 1)
                        }
                    }
                    .padding(.vertical,10)
                    .padding(.horizontal,20)
                    
                    Spacer()
                    
                    VStack(alignment: .leading, spacing: 0) {
                        Text("\(nextLocationName)까지 남은 거리")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                        
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text("\(nextLocationDistance, specifier: "%.2f")")
                                .font(.system(size: 50, weight: .bold))
                                .foregroundColor(.white)
                            Text("km")
                                .font(.system(size: 25, weight: .semibold))
                                .foregroundColor(.white)
                        }
                        
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color(hex: 0xEAEAEA))
                                .frame(width: 316, height: 10)
                            
                            Capsule()
                                .fill(Color(hex: 0xFF6D19))
                                .frame(width: 316*(displayTotalDistance/(Checkpoint.nextLocation(totalDistanceKM: displayTotalDistance).targetDistanceKM)), height: 10)
                            
                            //현재 진행률
                            Capsule()
                                .fill(Color(hex: 0xC9FF3F))
                                .frame(width: 316*(myCurrentDistance/(Checkpoint.nextLocation(totalDistanceKM: displayTotalDistance).targetDistanceKM)), height: 10)
                        }
                        .padding(.top,21)
                    }
                    .padding(.horizontal,23)
                    .padding(.top,40)
                    .padding(.bottom, 41)
                    
                    // 카드 스타일링 핵심
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .background(.ultraThinMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.white.opacity(0.1))
                            )
                    )
                    .cornerRadius(16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                    )
                    
                    
                    HStack(alignment: .center, spacing: 22){
                        Button(action: {isProfilePresented = true
                        }) {
                            VStack(spacing: 0) {
                                Text(user.nickname)
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                
                                // 3D 캐릭터 이미지
                                Character3DView(
                                    modelName: "character_main_2",
                                )
                                .frame(height: 120)
                                
                                Text("\(myTotalDistanceKM, specifier: "%.2f")km")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            .frame(maxWidth: .infinity) // 화면을 반반씩 나눠 가지도록 설정
                            .frame(height: 220)         // 카드 높이 고정
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .background(.ultraThinMaterial)
                            )
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        Button(action: {
                            showDeleteFriendAlert = true
                        }) {
                            ZStack {
                                VStack(spacing: 0) {
                                    Text(friend.nickname)
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(.white)
                                    
                                    // 3D 캐릭터 이미지, 친구가 러닝 중이면 움직임
                                    if friend.isRunning {
                                        Character3DView(
                                            modelName: "character_running_light",
                                            yAngle: 30.0,
                                            partColors: [
                                                "Cap_modeling" : .blue,
                                            ]
                                        )
                                        .frame(height: 140)
                                        .padding(.vertical, -10)
                                    } else {
                                        Character3DView(
                                            modelName: "character_main_1",
                                        )
                                        .frame(height: 120)
                                    }
                                    
                                    Text("\(friendCurrentDistance, specifier: "%.2f")km")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(.white)
                                }
                                .frame(maxWidth: .infinity) // 화면을 반반씩 나눠 가지도록 설정
                                .frame(height: 220)         // 카드 높이 고정
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .background(.ultraThinMaterial)
                                )
                                .cornerRadius(16)
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                        .onAppear {
                            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                                isGlowing = true
                            }
                        }
                        
                    }
                    .padding(20)
                    
                    Spacer()
                    
                    Button(action: {
                        user.isRunning = true
                        
                        
                        // 2. 바뀐 상태를 서버에 즉시 업데이트 (친구에게 푸시가 날아감!)
                        Task {
                            do {
                                try await cloudManager.saveUser(user)
                                print("☁️ [상태 변경] 러닝 시작! 서버에 isRunning = true 저장 완료")
                                
                                try await cloudManager.sendRunStartEvent(senderID: user.id)
                                                                print("🎟️ [알림 티켓] 서버에 RunEvent 전송 완료!")
                            } catch {
                                print("☁️ [상태 변경 에러]: \(error)")
                            }
                        }
                        
                        viewModel.syncedTotalDistanceKM = totalDistanceKM
                        
                        withAnimation(.easeInOut) {
                            viewModel.startCountdownPhase(currentUser: user)
                        }
                    }) {
                        Text("러닝 시작")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(Color(hex: 0x222222))
                            .frame(width: 334, height: 52)
                            .background(.white)
                            .cornerRadius(30)
                    }
                    // 카운트다운 중이거나 이미 달리는 중일 때는 버튼이 중복으로 눌리지 않게 막아줍니다.
                    //.disabled(viewModel.isCountingDown || viewModel.runningStatus != .ready)
                }
            }
            .navigationDestination(isPresented: $showRecordView) {
                RecordIView(
                    myUser: user,
                    friendUser: friend
                )
            }
            .overlay {
                if isProfilePresented {
                    ProfileEditOverlay(
                        user: $user,
                        isPresented: $isProfilePresented
                    )
                }
            }
        }
        .fullScreenCover(isPresented: Binding(
            get: { viewModel.runningStatus != .ready },
            set: { isPresented in
                // X 버튼 등을 통해 모달이 완전히 닫힐 때 ready(대기 상태)로 초기화
                if !isPresented { viewModel.runningStatus = .ready }
            }
        )) {
            // ZStack으로 감싸 컴파일러가 '단일 뷰 구조'로 명확하게 인식하도록 가이드를 줍니다.
            ZStack {
                switch viewModel.runningStatus {
                case .start, .pause:
                    // 달리는 중이거나 일시정지일 때는 무조건 러닝 실시간 측정 화면
                    PhoneRunningView(viewModel: self.viewModel, user: $user, friend: friend, checkpoint: Checkpoint.currentLocation(totalDistanceKM: self.totalDistanceKM))
                    
                case .checkpoint:
                    // 체크포인트 달성 상태 진입 시 브릿지 화면 노출
                    if let checkpointData = viewModel.activeCheckpoint {
                        CheckpointAchievementView(
                            checkpoint: checkpointData,
                            onConfirm: {
                                // '계속해서 달리기' 버튼 클릭 시 다시 달리기(.start) 상태로 복귀!
                                viewModel.runningStatus = .start
                            }
                        )
                    } else {
                        EmptyView()
                    }
                    
                case .stop:
                    // 러닝 종료 및 요약 화면 상태
                    if let data = viewModel.summaryData {
                        RunningSummaryView(
                            distanceKM: data.distanceKM,
                            durationSeconds: TimeInterval(viewModel.secondsElapsed),
                            paceString: data.paceString,
                            checkpoint: Checkpoint.currentLocation(totalDistanceKM: viewModel.totalAccumulatedDistanceKM),
                            isCheckpointReached: viewModel.activeCheckpoint != nil
                        )
                    } else {
                        EmptyView()
                    }
                    
                case .ready:
                    EmptyView()
                }
            }
            .animation(.easeInOut(duration: 0.3), value: viewModel.runningStatus)
        }
        .overlay(content: {
            if showDeleteFriendAlert {
                DeleteFriendOverlay(
                    isPresented: $showDeleteFriendAlert,
                    onDelete: {
                        Task {
                            await deleteFriend()
                        }
                    }
                )
            }
        })
        // 워치가 언제 연결되든 최신 누적 거리를 보내줄 수 있게, 또 워치 러닝 종료 시 CloudKit에 저장할 유저를 알 수 있게 항상 최신값으로 유지
        .onAppear {
            PhoneNetManager.shared.currentTotalDistanceKM = totalDistanceKM
            PhoneNetManager.shared.currentUserID = user.id
            Task {
                await cloudManager.subscribeToFriendRunning(friendID: friend.id)
            }
        }
        .onChange(of: totalDistanceKM) { _, newValue in
            PhoneNetManager.shared.currentTotalDistanceKM = newValue
        }
        
    }
}

#Preview {
    HomeView(user: .constant(
        UserData(
            id: "preview-user",
            nickname: "루크",
            inviteCode: "#123456",
            totalDistanceKM: 50,
            liveDistanceKM: 0,
            isRunning: false,
            roomID: nil
        )
    ), friend: UserData(
        id: "preview-friend",
        nickname: "젠",
        inviteCode: "#654321",
        totalDistanceKM: 0,
        liveDistanceKM: 0,
        isRunning: true,
        roomID: "preview-room"
    ), checkpoint: .antarcticStation,
             viewModel: PhoneRunningViewModel()
    )
}
