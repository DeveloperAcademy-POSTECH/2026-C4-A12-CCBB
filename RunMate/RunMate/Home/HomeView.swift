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
        RunMateRoute.nextLocation(totalDistanceKM: totalDistanceKM).name
    }
    var body: some View {
        
        VStack {
            VStack(alignment: .leading, spacing: 12) {
                Text("\(nextLocationName)까지 남은 거리")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("0")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(.white)
                    Text("km")
                        .font(.title2)
                        .foregroundColor(.white)
                }
                
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 316, height: 10)
                    
                    //현재 진행률
                    Capsule()
                        .fill(Color.white)
                        .frame(width: 200, height: 10)
                }
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
            // 카드 스타일링 핵심
            .background(Color(red: 0.15, green: 0.15, blue: 0.15))
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1) // 얇은 테두리
            )
        }
        .padding()
    }
}

#Preview {
    HomeView(myTotalDistanceKM: 12.4, friendTotalDistanceKM: 8.2)
}
