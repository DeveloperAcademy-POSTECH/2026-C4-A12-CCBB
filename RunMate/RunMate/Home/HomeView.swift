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
    
    @State private var isProfilePresented = false
    @ObservedObject var viewModel: PhoneRunningViewModel // 기존 뷰모델
    @State private var isCountingDown = false   // 카운트다운 트리거용 로컬 상태
    
    
    private var myTotalDistanceKM: Double {
        user.totalDistanceKM
    }
    
    private var friendTotalDistanceKM: Double {
        friend.totalDistanceKM
    }
    private var totalDistanceKM: Double {
        myTotalDistanceKM + friendTotalDistanceKM
    }
    
    var nextLocationName: String{
        Checkpoint.nextLocation(totalDistanceKM: totalDistanceKM).rawValue
    }
    
    var nextLocationDistance: Double{
        Checkpoint.nextLocation(totalDistanceKM: totalDistanceKM).targetDistanceKM - totalDistanceKM
    }
    
    var body: some View {
        NavigationStack{
            ZStack{
                Image("SEOUL") // Assets에 넣은 이미지 이름
                    .resizable()         // 이미지를 화면 크기에 맞게 조절 가능하도록 설정
                //   .scaledToFill()      // 비율을 유지하면서 화면에 꽉 차게 덮기
                    .ignoresSafeArea()   // 위쪽 노치와 아래쪽 홈바 영역까지 무시하고 꽉 채우기
                VStack (spacing:0) {
                    
                    
                    HStack{
                        Text("\(Checkpoint.currentLocation(totalDistanceKM: totalDistanceKM).rawValue)")
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .font(.system(size: 35, weight: .semibold))
                            .foregroundColor(.white)
                        Spacer()
                        NavigationLink {
                            RecordIView(
                                    myDistance: myTotalDistanceKM,
                                    friendDistance: friendTotalDistanceKM
                                )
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
                                .frame(width: 316*(totalDistanceKM/(Checkpoint.nextLocation(totalDistanceKM: totalDistanceKM).targetDistanceKM)), height: 10)
                            
                            //현재 진행률
                            Capsule()
                                .fill(Color(hex: 0xC9FF3F))
                                .frame(width: 316*(myTotalDistanceKM/(Checkpoint.nextLocation(totalDistanceKM: totalDistanceKM).targetDistanceKM)), height: 10)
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
                            VStack(spacing: 12) {
                                Text(user.nickname)
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                
                                // 3D 캐릭터 이미지 (임시로 SF Symbol 사용)
                                Image(systemName: "figure.walk")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 80)
                                    .foregroundColor(.white)
                                    .padding(.vertical,15)
                                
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
                        }) {
                            VStack(spacing: 12) {
                                Text(friend.nickname)
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                
                                // 3D 캐릭터 이미지 (임시로 SF Symbol 사용)
                                Image(systemName: "figure.walk")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 80)
                                    .foregroundColor(.white)
                                    .padding(.vertical,15)
                                
                                Text("\(friendTotalDistanceKM, specifier: "%.2f")km")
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
                        
                        
                    }
                    .padding(20)
                    
                    Spacer()
                    
                    Button(action: {
                        withAnimation(.easeInOut) {
                            viewModel.startCountdownPhase()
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
                
            }.overlay {
                if isProfilePresented {
                    ProfileEditOverlay(
                        user: $user,
                        isPresented: $isProfilePresented
                    )
                }
            }
            //        .fullScreenCover(isPresented: Binding(
            //                    get: { viewModel.runningStatus == .start || viewModel.runningStatus == .pause },
            //                    set: { _ in }
            //                )) {
            //                    PhoneRunningView(viewModel: self.viewModel)
            //                }
            //
            //        .fullScreenCover(isPresented: $viewModel.showSummary, onDismiss: {
            //            // 🚨 [유저 요구사항 반영] X 버튼을 눌러 요약 화면이 최종 'onDismiss' 될 때 비로소 .ready로 리셋!
            //            // 이렇게 하면 요약 화면이 떠 있는 동안에는 메인 화면이 뒤에서 함부로 초기화되지 않습니다.
            //            viewModel.runningStatus = .ready
            //        }) {
            //            if let data = viewModel.summaryData {
            //                RunningSummaryView(
            //                    distanceKM: data.distanceKM,
            //                    durationSeconds: TimeInterval(viewModel.secondsElapsed),
            //                    paceString: data.paceString,
            //                    currentCheckpointName: "서울",
            //                    bgImageName: "SEOUL"
            //                )
            //            }
            //        }
            //        .fullScreenCover(isPresented: Binding(
            //            get: { viewModel.runningStatus != .ready }, // ready가 아니면 무조건 모달 유지!
            //            set: { isPresented in
            //                // X 버튼(dismiss)을 눌러 모달이 닫힐 때 비로소 .ready로 초기화
            //                if !isPresented { viewModel.runningStatus = .ready }
            //            }
            //        )) {
            //            // 🔥 모달창 내부에서 상태에 따라 화면만 교체합니다.
            //            Group {
            //                // 종료(.stop) 상태면 요약 화면 렌더링
            //                if viewModel.runningStatus == .stop {
            //                    if let data = viewModel.summaryData {
            //                        RunningSummaryView(
            //                            distanceKM: data.distanceKM,
            //                            durationSeconds: TimeInterval(viewModel.secondsElapsed),
            //                            paceString: data.paceString,
            //                            currentCheckpointName: "수원",
            //                            bgImageName: "SUWON"
            //                        )
            //                    }
            //                }
            //                // 그 외(.start, .pause) 상태면 러닝 측정 화면 렌더링
            //                else {
            //                    PhoneRunningView(viewModel: self.viewModel)
            //                }
            //            }
            //            // (선택) 화면이 교체될 때 딱딱하게 바뀌지 않고 스르륵(Crossfade) 바뀌게 하려면 추가
            //            .animation(.easeInOut, value: viewModel.runningStatus)
            //        }
            // 💡 1개의 fullScreenCover로 통합 관리합니다.
            .fullScreenCover(isPresented: Binding(
                get: { viewModel.runningStatus != .ready },
                set: { isPresented in
                    // X 버튼 등을 통해 모달이 완전히 닫힐 때 ready(대기 상태)로 초기화
                    if !isPresented { viewModel.runningStatus = .ready }
                }
            )) {
                // 💡 ZStack으로 감싸 컴파일러가 '단일 뷰 구조'로 명확하게 인식하도록 가이드를 줍니다.
                ZStack {
                    switch viewModel.runningStatus {
                    case .start, .pause:
                        // 🏃‍♂️ 달리는 중이거나 일시정지일 때는 무조건 러닝 실시간 측정 화면
                        PhoneRunningView(viewModel: self.viewModel)
                        
                    case .checkpoint:
                        // 🏆 체크포인트 달성 상태 진입 시 브릿지 화면 노출
                        if let checkpointData = viewModel.activeCheckpoint {
                            CheckpointAchievementView(
                                checkpoint: checkpointData,
                                onConfirm: {
                                    // '계속해서 달리기' 버튼 클릭 시 다시 달리기(.start) 상태로 복귀!
                                    viewModel.runningStatus = .start
                                }
                            )
                        } else {
                            EmptyView() // 🛡️ 데이터 nil 방어벽
                        }
                        
                    case .stop:
                        // 🏁 러닝 종료 및 요약 화면 상태
                        if let data = viewModel.summaryData {
                            RunningSummaryView(
                                distanceKM: data.distanceKM,
                                durationSeconds: TimeInterval(viewModel.secondsElapsed),
                                paceString: data.paceString,
                                checkpoint: Checkpoint.currentLocation(totalDistanceKM: viewModel.totalAccumulatedDistanceKM)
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
        totalDistanceKM: 13.27,
        liveDistanceKM: 0,
        isRunning: false,
        roomID: "preview-room"
    ),viewModel: PhoneRunningViewModel()
    )
}
