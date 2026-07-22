//
//  RunningSummaryView.swift
//  RunMate
//
//  Created by 최정원 on 7/18/26.
//

import SwiftUI

struct RunningSummaryView: View {
    @Environment(\.dismiss) private var dismiss
    
    // 이 모든 데이터를 동적으로 연결 필요
    let distanceKM: Double
    let durationSeconds: TimeInterval
    let paceString: String
    
    let checkpoint: Checkpoint
    let isCheckpointReached: Bool

    var body: some View {
        ZStack {
            Image(checkpoint.bgImageName)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .blur(radius: 8)
            
            // 딤 처리
            Color(hex: 0x121212).opacity(0.5)
                .ignoresSafeArea()
            
            // 컨페티
            Image("confetti")
                .resizable()
                .scaledToFit()
            
            // 메인 콘텐츠 세션
            VStack(spacing: 0) {
                
                // 상단 닫기(X) 버튼 레이아웃 (상단 고정)
                HStack {
                    Spacer()
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.title2).bold()
                            .foregroundColor(.white)
                            .padding(16)
                    }
                }
                .padding(.horizontal, 10)
                .padding(.top, 10)
                
                Spacer()
                
                VStack(spacing: 0) {
                    
                    if isCheckpointReached {
                        // 말풍선
                        VStack(spacing: 0) {
                            Text("\(checkpoint.id.을를) 돌파했네요!")
                                .font(.callout).bold()
                                .foregroundColor(.black)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 14)
                                .background(Color.white)
                                .cornerRadius(24)
                            
                            // 말풍선 아래 작은 꼬리 모양 연출
                            Image(systemName: "arrowtriangle.down.fill")
                                .resizable()
                                .frame(width: 24, height: 12)
                                .foregroundColor(.white)
                                .offset(x: 40, y: -1)
                        }
                        .padding(.bottom, 16)
                    }
                    
                    // 캐릭터
                    HStack(spacing: -80) {
                        Character3DView(modelName: "character_main_Y")
                            .frame(height: 250)
                            .padding(.top, 20)
                        
                        Character3DView(modelName: "character_main_B")
                            .frame(height: 250)
                            .padding(.top, 20)
                    }
                    
                    // 측정 지표 리포트 카드
                    VStack(spacing: 18) {
                        summaryRow(title: "이동거리", value: String(format: "%.2fkm", distanceKM))
                        summaryRow(title: "시간", value: formatSecondsToHMS(durationSeconds))
                        summaryRow(title: "페이스", value: "\(paceString)/km")
                    }
                    .padding(.horizontal, 36)
                }
                
                Spacer()
                Spacer()
            }
        }
        .navigationBarHidden(true)
    }
    
    // 기기별 화면 너비를 가져와 반응형 가이드 라인을 잡습니다.
    private var screenWidth: CGFloat {
        UIScreen.main.bounds.width
    }
    
    @ViewBuilder
    private func summaryRow(title: String, value: String) -> some View {
        HStack(spacing: 0) {
            // 항목 이름
            Text(title)
                .font(.title2)
                .foregroundColor(.white)
                .frame(width: screenWidth * 0.25, alignment: .leading)
            
            Spacer()
            
            // 수치 값
            Text(value)
                .font(.title2).bold()
                .foregroundColor(.white)
                .frame(width: screenWidth * 0.42, alignment: .trailing)
        }
        .frame(width: screenWidth * 0.7)
    }
    
    // 초 단위를 00:00:00 포맷으로 변환해 주는 로직
    private func formatSecondsToHMS(_ totalSeconds: TimeInterval) -> String {
        let hours = Int(totalSeconds) / 3600
        let minutes = (Int(totalSeconds) % 3600) / 60
        let seconds = Int(totalSeconds) % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
}

#Preview {
    RunningSummaryView(
        distanceKM: 13.46,
        durationSeconds: 2523,
        paceString: "07’59”",
        checkpoint: .sahara,
        isCheckpointReached: true
    )
}
