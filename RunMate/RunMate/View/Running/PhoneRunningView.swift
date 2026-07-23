//
//  RunningView.swift
//  RunMate
//
//  Created by 최정원 on 7/13/26.


import SwiftUI

struct PhoneRunningView: View {
    @ObservedObject var viewModel: PhoneRunningViewModel
    @Binding var user: UserData
    let friend: UserData
    let checkpoint: Checkpoint
    let cloudManager = CloudKitManager()
    
    private var currentCheckpoint: Checkpoint {
        return viewModel.activeCheckpoint ?? checkpoint
    }
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            // 배경 이미지
            Image(currentCheckpoint.bgImageName)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .id(currentCheckpoint.id) // ID 변경을 감지하여 뷰를 새로 그리지 않고 트랜지션만 수행
                .transition(.opacity)
                .animation(.easeInOut(duration: 0.5), value: currentCheckpoint.id)
            
            VStack(spacing: 0) {
                // 프로그레스 바 & 지역 이름
                VStack(spacing: 0) {
                    // (현재 거리 / 목표 거리)
                    CustomProgressBar(
                        currentValue: viewModel.liveRunningData.distanceKM,
                        targetValue: currentCheckpoint.targetDistanceKM
                    )
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                    
                    Text(currentCheckpoint.id)
                        .font(.title).bold()
                        .foregroundColor(.white)
                    
                    Text(viewModel.liveRunningData.durationString)
                        .font(.title3).bold()
                        .foregroundStyle(.white)
                }
                .padding(.top, 60)
                
                Spacer()
                
                // 실시간 km
                HStack(alignment: .lastTextBaseline, spacing: 4) {
                    Text(String(format: "%.2f", viewModel.liveRunningData.distanceKM)) // 소수점 두 자리
                        .font(.system(size: 72, weight: .bold, design: .default))
                        .foregroundColor(.white)
                    
                    Text("km")
                        .font(.title2).bold()
                        .foregroundColor(.white)
                }
                
                
                // 캐릭터
//                ZStack {
//                    if viewModel.runningStatus == .start {
//                        if user.isRunning && friend.isRunning {
//                            HStack(spacing: -80) {
//                                Character3DView(
//                                    modelName: "character_running_light",
//                                    yAngle: 30.0,
//                                )
//                                .frame(height: 350)
//                                .padding(.top, 16)
//                                .padding(.leading, 30)
//                                
//                                Character3DView(
//                                    modelName: "character_running_light",
//                                    yAngle: 30.0,
//                                    partColors: [
//                                        "Cap_modeling" : .blue,
//                                    ]
//                                )
//                                .frame(height: 200)
//                                .padding(.top, 40)
//                                .padding(.trailing, -16)
//                            }
//                        } else if user.isRunning || friend.isRunning {
//                            Character3DView(
//                                modelName: "character_running_light",
//                                yAngle: 30.0,
//                            )
//                            .frame(height: 350)
//                            .padding(.top, 16)
//                        }
//                    } else if viewModel.runningStatus == .pause {
//                        // 러닝 일시정지하면 캐릭터도 멈추기
//                        if user.isRunning && friend.isRunning {
//                            HStack(spacing: -80) {
//                                Character3DView(
//                                    modelName: "character_main_2",
//                                    yAngle: 30.0,
//                                )
//                                .frame(height: 300)
//                                .padding(.top, 16)
//                                .padding(.leading, 30)
//                                
//                                Character3DView(
//                                    modelName: "character_main_1",
//                                    yAngle: 30.0,
//                                )
//                                .frame(height: 200)
//                                .padding(.top, 40)
//                                .padding(.trailing, -16)
//                            }
//                        } else if user.isRunning || friend.isRunning {
//                            Character3DView(
//                                modelName: "character_main_2",
//                                yAngle: 30.0,
//                            )
//                            .frame(height: 300)
//                            .padding(.top, 8)
//                        }
//                    }
//                }
//                .frame(height: 350)
    
                ZStack {
                    if viewModel.runningStatus == .pause {
                        if user.isRunning && friend.isRunning {
                            HStack(spacing: -80) {
                                Character3DView(modelName: "character_main_2", yAngle: 30.0)
                                    .frame(height: 300)
                                    .padding(.top, 16)
                                    .padding(.leading, 30)
                                
                                Character3DView(modelName: "character_main_1", yAngle: 30.0)
                                    .frame(height: 200)
                                    .padding(.top, 40)
                                    .padding(.trailing, -16)
                            }
                        } else if user.isRunning || friend.isRunning {
                            Character3DView(modelName: "character_main_2", yAngle: 30.0)
                                .frame(height: 300)
                                .padding(.top, 8)
                        }
                    } else {
                        if user.isRunning && friend.isRunning {
                            HStack(spacing: -80) {
                                Character3DView(modelName: "character_running_light", yAngle: 30.0)
                                    .frame(height: 350)
                                    .padding(.top, 16)
                                    .padding(.leading, 30)
                                
                                Character3DView(
                                    modelName: "character_running_light",
                                    yAngle: 30.0,
                                    partColors: ["Cap_modeling" : .blue]
                                )
                                .frame(height: 200)
                                .padding(.top, 40)
                                .padding(.trailing, -16)
                            }
                        } else if user.isRunning || friend.isRunning {
                            Character3DView(modelName: "character_running_light", yAngle: 30.0)
                                .frame(height: 350)
                                .padding(.top, 16)
                        }
                    }                }
                .frame(height: 350)
                
                Spacer()
                
                HStack(spacing: 16) {
                    // 일시정지 버튼
                    Button(action: {
                        if viewModel.runningStatus == .start {
                            viewModel.pauseRunningOnPhone()
                        } else {
                            viewModel.resumeRunningOnPhone()
                        }
                    }) {
                        Text(viewModel.runningStatus == .start ? "일시정지" : "러닝 재개")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 38)
                            .cornerRadius(30)
                    }
                    .buttonStyle(.glass)
                    
                    
                    // 러닝 종료 버튼
                    Button(action: {
                        viewModel.stopRunningOnPhone(currentUser: $user, cloudManager: cloudManager)
                    }) {
                        Text("러닝 종료")
                            .font(.headline)
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(Color.white)
                            .cornerRadius(30)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
            
            // 💡 3. 체크포인트 달성 팝업 오버레이 (상태가 .checkpoint일 때 위에 스무스하게 올림)
            if viewModel.runningStatus == .checkpoint {
                CheckpointAchievementView(
                    checkpoint: currentCheckpoint, // 💡 activeCheckpoint -> checkpoint 로 이름 변경
                    onConfirm: {
                        // 💡 viewModel 대신 확인 버튼 클릭 시 실행할 동작(다시 달리기 상태로 전환)을 전달
                        withAnimation(.easeInOut) {
                            viewModel.runningStatus = .start
                        }
                    }
                )
                .transition(.opacity.combined(with: .scale(scale: 0.95)))
                .zIndex(2.0)
            }
            
            CountdownOverlayView(viewModel: viewModel, checkpoint: checkpoint)
            .opacity(viewModel.isCountingDown ? 1.0 : 0.0)
            .zIndex(1.0) // 다른 뷰보다 무조건 위에 그리도록 고정
        }
        .animation(.easeInOut(duration: 0.3), value: viewModel.runningStatus)
        .animation(.easeInOut(duration: 0.3), value: viewModel.isCountingDown)
        .onAppear {
            viewModel.startCountdownTimer()
        }
    }
}

// 프로그레스 바 - 실시간 계산
struct CustomProgressBar: View {
    var currentValue: Double
    var targetValue: Double
    
    // 목표 대비 현재 진행 비율 계산
    private var progressRatio: CGFloat {
        guard targetValue > 0 else { return 0 }
        return CGFloat(min(currentValue / targetValue, 1.0))
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // 백그라운드 레일 (반투명 회색 바탕)
                Capsule()
                    .fill(Color.white.opacity(0.2))
                    .frame(height: 6)
                
                // 게이지 바
                Capsule()
                    .fill(Color.white)
                    .frame(width: geometry.size.width * progressRatio, height: 6)
                    // 값이 바뀔 때 스무스하게 
                    .animation(.linear(duration: 0.5), value: currentValue)
            }
        }
        .frame(height: 6) // GeometryReader 컴포넌트 높이 고정
    }
}

#Preview {
    PhoneRunningView(
            viewModel: PhoneRunningViewModel(),
            user: .constant(UserData(
                id: "test_id",
                nickname: "테스트유저",
                inviteCode: "#000000",
                totalDistanceKM: 0.0,
                liveDistanceKM: 0.0,
                isRunning: true,
                roomID: nil
            )), friend: UserData(
                id: "preview-friend",
                nickname: "젠",
                inviteCode: "#654321",
                totalDistanceKM: 0,
                liveDistanceKM: 0,
                isRunning: false,
                roomID: "preview-room"
            ),
            checkpoint: .antarcticStation
        )
}
