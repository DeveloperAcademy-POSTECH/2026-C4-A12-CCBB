//
//  NoFriendHomeView.swift
//  RunMate
//
//  Created by Jeongbin on 7/15/26.
//

import SwiftUI

struct NoFriendHomeView: View {
    @Binding var user: UserData
    @State private var isProfilePresented = false
    @State private var isFriendPresented = false
    
    var body: some View {
        ZStack{
            Color(hex: 0x121212)
                .ignoresSafeArea()   // 위쪽 노치와 아래쪽 홈바 영역까지 무시하고 꽉 채우기
            VStack (spacing:0) {
                HStack{
                    Text("서울")
                    //.frame(maxWidth: .infinity, alignment: .leading)
                        .font(.system(size: 35, weight: .semibold))
                        .foregroundColor(Color(hex:0x121212))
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
                    .disabled(true)
                    .opacity(0.4)
                }
                .padding(.vertical,10)
                .padding(.horizontal,20)
                
                Spacer()
                
                VStack(alignment: .leading, spacing: 0) {
                    Text("남은 거리")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                    
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("0")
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
                    Button{isProfilePresented = true}label: {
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
                            
                            Text("0km")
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
                    
                    Button{isFriendPresented = true
                    }label: {
                        VStack(spacing: 12) {
                            Text("\(Image(systemName: "plus"))")
                                .font(.system(size: 22, weight: .bold))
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
                .disabled(true)
                .opacity(0.4)
                // .buttonStyle(PlainButtonStyle())
            }
            
        }
        .overlay {
            if isProfilePresented {
                ProfileEditOverlay(
                    user: $user,
                    isPresented: $isProfilePresented
                )
            }
            else if isFriendPresented {
                FriendAddOverlay(
                    user: $user,
                    isPresented: $isFriendPresented
                )
            }
        }
    }
}

#Preview {
    NoFriendHomeView(
        user: .constant(
            UserData(
                id: "preview-user",
                nickname: "루크",
                inviteCode: "#123456",
                totalDistanceKM: 0,
                liveDistanceKM: 0,
                isRunning: false,
                roomID: nil
            )
        )
    )
}


struct ProfileEditOverlay: View {
    @Binding var user: UserData
    @Binding var isPresented: Bool
    
    @State private var draftNickname = ""
    @State private var isSaving = false
    @FocusState private var isNicknameFocused: Bool
    
    private let cloudManager = CloudKitManager()
    
    private var trimmedNickname: String {
        draftNickname.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 27) {
                VStack(alignment: .leading, spacing: 6){
                    Text("내 코드")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.white)
                    
                    Text(user.inviteCode)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color(hex: 0xC9FF3F))
                    
                }
                VStack(alignment:.leading, spacing:16){
                    Text("닉네임 변경하기")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.white)
                    
                    HStack {
                        TextField("", text: $draftNickname)
                            .focused($isNicknameFocused)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .frame(height: 48)
                            .background(.gray.opacity(0.65), in: Capsule())
                            .onChange(of: draftNickname) { _, newValue in
                                if newValue.count > 6 {
                                    draftNickname = String(newValue.prefix(6))
                                }
                            }
                        
                        Text("\(draftNickname.count)/6")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.5))
                    }
                }
                
                HStack(spacing: 8) {
                    Button(action: {
                        isPresented = false
                    }) {
                        Text("취소")
                            .frame(maxWidth: .infinity, minHeight: 46) // 💡 프레임을 버튼 라벨 안으로 이동!
                    }
                    .background(.gray.opacity(0.7), in: Capsule())
                    .foregroundStyle(.white)
                    
                    Button{
                        Task {
                            guard !trimmedNickname.isEmpty else { return }
                            
                            isSaving = true
                            defer { isSaving = false }
                            
                            do {
                                var updatedUser = user
                                updatedUser.nickname = trimmedNickname
                                
                                try await cloudManager.saveUser(updatedUser)
                                
                                await MainActor.run {
                                    self.user = updatedUser // 이 순간 즉시 HomeView의 닉네임이 바뀜
                                    self.isPresented = false // 창 닫기
                                }
                            } catch {
                                print("닉네임 변경 실패:", error)
                            }
                        }
                    } label: {
                        Text("변경")
                            .frame(maxWidth: .infinity, minHeight: 46)
                            .contentShape(Capsule())
                    }
                    .background(.white, in: Capsule())
                    .foregroundStyle(.black)
                    .disabled(
                        trimmedNickname.isEmpty ||
                        //     trimmedNickname == user.nickname ||
                        isSaving
                    )
                }
            }
            .padding(24)
            .background(Color(hex: 0x2F2F31), in: RoundedRectangle(cornerRadius: 24))
            .padding(.horizontal, 36)
        }
        .onAppear {
            draftNickname = user.nickname
            
            DispatchQueue.main.async {
                isNicknameFocused = true // 키보드 자동 표시
            }
        }
    }
}
