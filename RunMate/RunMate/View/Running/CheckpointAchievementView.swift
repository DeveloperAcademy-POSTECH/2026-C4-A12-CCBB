//
//  CheckpointAchievementView.swift
//  RunMate
//
//  Created by 최정원 on 7/15/26.
//

import SwiftUI

struct CheckpointAchievementView: View {    
    let checkpoint: Checkpoint
    var onConfirm: () -> Void
    
    var body: some View {
        ZStack {
            // 체크포인트 따라 이미지도 변경 필요
            Image(checkpoint.bgImageName)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .blur(radius: 10)
            
            // 딤 처리
            Color(hex: 0x191919)
                .opacity(0.5)
                .ignoresSafeArea()
            
            // 컨페티
            Image("confetti")
                .scaledToFit()
            
            VStack(spacing: 0) {
                Spacer()
                
                VStack(spacing: 8) {
                    Text("축하해요!")
                        .font(.title2)
                        .foregroundColor(.white)
                    
                    Text("\(checkpoint.rawValue) 도착!")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundColor(.white)
                }
                .padding(.bottom, 40)
                
                // 캐릭터
                Image("character_mockup_clap")
                
                Spacer()
                
                Button(action: {
                    withAnimation(.easeInOut) {
                        onConfirm()
                    }
                }) {
                    Text("확인")
                        .font(.headline)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 60)
                        .background(Color.white)
                        .cornerRadius(30) 
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
        }
        .onAppear {
            HapticManager.shared.notification(type: .success)
        }
    }
}


#Preview {
    CheckpointAchievementView(
        checkpoint: .sahara,
        onConfirm: {}
    )
}
