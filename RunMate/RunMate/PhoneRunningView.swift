//
//  RunningView.swift
//  RunMate
//
//  Created by 최정원 on 7/13/26.
//

import SwiftUI

struct PhoneRunningView: View {
    // 실시간 데이터를 관찰할 뷰모델 (HealthKit 및 위치 데이터가 연동되는 변수)
    @StateObject private var viewModel = PhoneRunningViewModel()
    
    // 목표 체크포인트 거리 설정 (예: 10km 미션)
    let targetDistance: Double = 10.0
    
    var body: some View {
        ZStack {
            // 1. 배경 이미지 (전체 화면 꽉 차게)
            Image("SEOUL") // 👈 준비하신 서울 야경 배경 이미지명 입력
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            // 2. 메인 UI 요소 레이어
            VStack(spacing: 0) {
                
                // [상단] 프로그레스 바 & 지역 텍스트 영역
                VStack(spacing: 20) {
                    // 커스텀 프로그레스 바 (현재 거리 / 목표 거리)
                    CustomProgressBar(
                        currentValue: viewModel.liveRunningData.distanceKM,
                        targetValue: targetDistance
                    )
                    .padding(.horizontal, 24)
                    
                    Text("서울")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                }
                .padding(.top, 20)
                
                Spacer()
                
                // [중앙] 실시간 거리 표시
                HStack(alignment: .lastTextBaseline, spacing: 4) {
                    // 실시간 소수점 2자리 거리 반영
                    Text(String(format: "%.2f", viewModel.liveRunningData.distanceKM))
                        .font(.system(size: 72, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("km")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(.white)
                }
                
                // [중앙 하단] 캐릭터 목업 이미지
                Image("running_character_mockup") // 👈 디자인 시안의 하얀 캐릭터 이미지명 입력
                    .resizable()
                    .scaledToFit()
                    .frame(height: 180) // 시안 비율에 맞게 높이 조절
                    .padding(.top, 20)
                
                Spacer()
                
                // [하단] 제어 버튼 인터페이스
                HStack(spacing: 16) {
                    // 일시정지 버튼 (반투명 스타일)
                    Button(action: {
                        // 일시정지 로직 트리거
                    }) {
                        Text("일시정지")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 60)
                            .background(Color.white.opacity(0.15))
                            .cornerRadius(30)
                            .overlay(
                                RoundedRectangle(cornerRadius: 30)
                                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
                            )
                    }
                    
                    // 러닝 종료 버튼 (불투명 흰색 스타일)
                    Button(action: {
                        viewModel.stopRunningOnPhone()
                    }) {
                        Text("러닝 종료")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 60)
                            .background(Color.white)
                            .cornerRadius(30)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
        .onAppear {
            // 화면이 나타나면 테스트용 혹은 실제 측정 시작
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

// MARK: - プレビュー (미리보기)
#Preview {
    PhoneRunningView()
}
