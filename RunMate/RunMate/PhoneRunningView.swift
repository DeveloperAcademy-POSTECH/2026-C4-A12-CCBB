//
//  RunningView.swift
//  RunMate
//
//  Created by 최정원 on 7/13/26.
//

import SwiftUI

struct PhoneRunningView: View {
    @StateObject private var viewModel = PhoneRunningViewModel()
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
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                }
                .padding(.top, 60)
                
                Spacer()
                
                // [중앙] 실시간 거리 표시
                HStack(alignment: .lastTextBaseline, spacing: 4) {
                    Text(String(format: "%.2f", viewModel.liveRunningData.distanceKM)) // 소수점 두 자리
                        .font(.system(size: 72, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("km")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(.white)
                }
                
                // 캐릭터
                Image("character_mockup")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 180)
                    .padding(.top, 20)
                
                Spacer()
                
                // [하단] 제어 버튼 인터페이스
                HStack(spacing: 16) {
                    // 일시정지 버튼
                    Button(action: {
                        // need action
                    }) {
                        Text("일시정지")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 38)
                            .cornerRadius(30)
//                            .background(
//                                LinearGradient(
//                                    colors: [Color.white.opacity(0.22), Color.white.opacity(0.06)],
//                                    startPoint: .topLeading, endPoint: .bottomTrailing
//                                )
//                            )
//                            .cornerRadius(30)
//                            .overlay(
//                                RoundedRectangle(cornerRadius: 30)
//                                    .stroke(Color.white.opacity(0.3), lineWidth: 1.5)
//                            )
                    }
                    .buttonStyle(.glass)
                    
                    
                    // 러닝 종료 버튼 (불투명 흰색 스타일)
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
        }
        .onAppear {
            // 화면이 나타나면 테스트용 혹은 실제 측정 시작
            viewModel.requestAuthorization()
            viewModel.startRunningOnPhone()
        }
    }
}

// MARK: - 📏 실시간 계산형 상단 프로그레스 바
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
                
                // 게이지 바 (흰색 실선이 채워지는 영역)
                Capsule()
                    .fill(Color.white)
                    .frame(width: geometry.size.width * progressRatio, height: 6)
                    // 값이 바뀔 때 스무스하게 차오르는 애니메이션 효과 적용
                    .animation(.linear(duration: 0.5), value: currentValue)
            }
        }
        .frame(height: 6) // GeometryReader 컴포넌트 높이 고정
    }
}

#Preview {
    PhoneRunningView()
}
