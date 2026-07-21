//
//  CountdownOverlayView.swift
//  RunMate
//
//  Created by 최정원 on 7/15/26.
//

import SwiftUI

struct CountdownOverlayView: View {
    @ObservedObject var viewModel: PhoneRunningViewModel
    let checkpoint: Checkpoint
    
    var body: some View {
        ZStack {
            // 사용자 체크포인트에 따라 이미지 변경 필요
            Image(checkpoint.bgImageName)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            // 딤 처리
            Color(hex: 0x121212).opacity(0.5)
                .ignoresSafeArea()
            
            // 3, 2, 1
            Text("\(viewModel.countdownSeconds)")
                .font(.system(size: 110, weight: .black))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                // 화면에 나타날 때 살짝 펄스(애니메이션) 효과 주기 (선택)
                .id(viewModel.countdownSeconds)
                .transition(.scale.combined(with: .opacity))
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: viewModel.countdownSeconds)
        }
    }
}

#Preview {
    CountdownOverlayView(viewModel: PhoneRunningViewModel(), checkpoint: .sahara)
}
