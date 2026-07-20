//
//  RunningView.swift
//  RunMate
//
//  Created by 최정원 on 7/13/26.
//

import SwiftUI

struct PhoneRunningView: View {
    @ObservedObject var viewModel: PhoneRunningViewModel
    let targetDistance = Checkpoint.suwon.targetDistanceKM // 사용자 누적 거리 바탕 현 위치로 설정할 수 있도록 수정 !!
    
    var body: some View {
        ZStack {
            // 배경 이미지 - 체크포인트 따라 바뀌도록 설계 필요
            Image("SEOUL")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 프로그레스 바 & 지역 이름
                VStack(spacing: 20) {
                    // (현재 거리 / 목표 거리)
                    CustomProgressBar(
                        currentValue: viewModel.liveRunningData.distanceKM,
                        targetValue: targetDistance
                    )
                    .padding(.horizontal, 24)
                    
                    Text("서울")
                        .font(.title).bold()
                        .foregroundColor(.white)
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
                // 추후 상황마다 분기 처리 필요!
                Image("character_mockup")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 180)
                    .padding(.top, 20)
                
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
                        viewModel.stopRunningOnPhone()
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
            
            CountdownOverlayView(viewModel: viewModel)
            .opacity(viewModel.isCountingDown ? 1.0 : 0.0)
            .zIndex(1.0) // 다른 뷰보다 무조건 위에 그리도록 고정
        }
        .animation(.easeInOut(duration: 0.3), value: viewModel.isCountingDown)
        .onAppear {
            viewModel.startCountdownTimer()
        }
//        .fullScreenCover(isPresented: $viewModel.showSummary, onDismiss: {
//            viewModel.runningStatus = .ready
//        }) {
//            if let data = viewModel.summaryData {
//                RunningSummaryView(
//                    distanceKM: data.distanceKM,
//                    durationSeconds: TimeInterval(viewModel.secondsElapsed),
//                    paceString: data.paceString,
//                    currentCheckpointName: "서울", // 실제 활성화된 체크포인트 데이터 변수 대입
//                    bgImageName: "SEOUL"            // 매칭되는 배경 이미지 에셋명 대입
//                )
//            }
//        }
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
    PhoneRunningView(viewModel: PhoneRunningViewModel())
}
