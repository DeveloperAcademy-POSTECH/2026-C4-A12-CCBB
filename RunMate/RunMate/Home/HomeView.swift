//
//  HomeView.swift
//  RunMate
//
//  Created by Jeongbin on 7/14/26.
//

import SwiftUI

struct HomeView: View {
    let myTotalDistanceKM: Double
    let friendTotalDistanceKM: Double
    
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
        ZStack{
            Color(hex: 0x121212).ignoresSafeArea()
            VStack {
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
                
                // 🎨 카드 스타일링 핵심
                .background(
                    RoundedRectangle(cornerRadius: 16)
                    // 사진의 채우기 10% 적용
                        .fill(Color.white.opacity(0.1))
                    // iOS 기본 배경 흐림(블러) 효과
                        .background(.ultraThinMaterial)
                )
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                )
            }
            .padding(20)
        }
        
    }
}

#Preview {
    HomeView(myTotalDistanceKM: 150, friendTotalDistanceKM: 200)
}
