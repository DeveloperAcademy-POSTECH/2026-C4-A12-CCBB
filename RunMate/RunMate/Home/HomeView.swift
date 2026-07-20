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
                    Button {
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
                
                // 🎨 카드 스타일링 핵심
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
                }) {
                    Text("러닝 시작")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Color(hex:0x222222))
                        .frame(width:334,height: 52)         // 카드 높이 고정
                        .background(.white)
                        .cornerRadius(30)
                }
                // .buttonStyle(PlainButtonStyle())
            }
            
        }.overlay {
            if isProfilePresented {
                ProfileEditOverlay(
                    user: $user,
                    isPresented: $isProfilePresented
                )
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
            totalDistanceKM: 0,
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
    )
    )
}

