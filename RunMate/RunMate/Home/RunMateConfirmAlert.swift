//
//  RunMateConfirmAlert.swift
//  RunMate
//
//  Created by 최정원 on 7/18/26.
//

import SwiftUI

struct RunMateConfirmAlert: View {
    @Binding var isPresented: Bool
    
    let title: String
    let description: String
    
    let confirmButtonTitle: String
    var onConfirm: () -> Void
    
    // 친구 삭제하기처럼 버튼 스타일과 위치를 바꿔야 하는지 여부
    var isDestructive: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            
            // 1. 텍스트 세션 (타이틀 & 본문)
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                
                Text(description)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.white.opacity(0.8))
                    .lineSpacing(4)
            }
            .padding(.top, 4)
            
            // 2. 하단 버튼 세션 (isDestructive 값에 따라 레이아웃 분기)
            HStack(spacing: 12) {
                if isDestructive {
                    //  삭제 스타일: [삭제(흰 배경+빨간 글씨)]  [취소(회색 배경)]
                    Button(action: {
                        onConfirm()
                    }) {
                        Text(confirmButtonTitle)
                            .font(.callout).bold()
                            .foregroundColor(.red) // 빨간색 글씨 강조
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(Color.white)
                            .cornerRadius(24)
                    }
                    
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.2)) { isPresented = false }
                    }) {
                        Text("취소")
                            .font(.callout)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            //.background(Color.white.opacity(0.3))
                            .cornerRadius(24)
                    }
                    .buttonStyle(.glass)
                } else {
                    // 일반 스타일: [취소(회색 배경)]  [확인(흰 배경+다크 그레이 글씨)]
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.2)) { isPresented = false }
                    }) {
                        Text("취소")
                            .font(.callout)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            //.background(Color.white.opacity(0.3))
                            .cornerRadius(24)
                    }
                    .buttonStyle(.glass)
                    
                    Button(action: {
                        onConfirm()
                    }) {
                        Text(confirmButtonTitle)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color(hex: 0x191919))
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(Color.white)
                            .cornerRadius(24)
                    }
                }
            }
        }
        .padding(24)
        .frame(width: 320)
        .background(Color(red: 0.18, green: 0.18, blue: 0.19))
        .cornerRadius(28)
        .shadow(color: Color.black.opacity(0.4), radius: 20, x: 0, y: 10)
        
    }
}

extension String {
    /// 한글 조사 결합을 위한 공통 계산 프로퍼티 (true: 받침 있음, false: 받침 없음)
    private var hasBatchim: Bool {
        guard let lastChar = self.last else { return false }
        
        let unicodeVal = lastChar.unicodeScalars[lastChar.unicodeScalars.startIndex].value
        // 한글 유니코드 범위(가 ~ 힣) 확인
        guard unicodeVal >= 0xAC00 && unicodeVal <= 0xD7A3 else { return false }
        
        // 28로 나눈 나머지가 0이면 받침이 없는 것임
        return (unicodeVal - 0xAC00) % 28 != 0
    }
    
    /// '은' 또는 '는'을 자동으로 붙여줍니다. (예: 젠은 / 루크는)
    var 은는: String {
        return self + (self.hasBatchim ? "은" : "는")
    }
    
    /// '을' 또는 '를'을 자동으로 붙여줍니다. (예: 젠을 / 루크를)
    var 을를: String {
        return self + (self.hasBatchim ? "을" : "를")
    }
    
    /// '이' 또는 '가'를 자동으로 붙여줍니다. (예: 젠이 / 루크가)
    var 이가: String {
        return self + (self.hasBatchim ? "이" : "가")
    }
}

#Preview {
    let friendName = "젠" // 입력된 코드의 주인 닉네임 변수
    
    ScrollView {
        VStack(spacing: 40) {
            
            // 1️⃣ 케이스 1: 친구 등록 확인
            VStack(alignment: .leading) {
                Text("Case 1: 친구 등록")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                RunMateConfirmAlert(
                    isPresented: .constant(true),
                    title: "친구 등록",
                    description: "\(friendName.을를) 친구로 등록할까요?",
                    confirmButtonTitle: "확인",
                    onConfirm: { print("친구 등록 승인") }
                )
            }
            
            // 2️⃣ 케이스 2: 등록 실패 알림
            VStack(alignment: .leading) {
                Text("Case 2: 등록 실패")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                RunMateConfirmAlert(
                    isPresented: .constant(true),
                    title: "등록 실패",
                    description: "\(friendName.은는) 이미 등록된 친구가 있어요.",
                    confirmButtonTitle: "확인",
                    onConfirm: { print("실패 팝업 확인 닫기") }
                )
            }
            
            // 3️⃣ 케이스 3: 친구 삭제하기 (버튼 반전 및 빨간 글씨 스타일)
            VStack(alignment: .leading) {
                Text("Case 3: 친구 삭제하기 (isDestructive: true)")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                RunMateConfirmAlert(
                    isPresented: .constant(true),
                    title: "친구 삭제하기",
                    description: "친구를 삭제하면 기록이 모두 초기화돼요.",
                    confirmButtonTitle: "삭제",
                    onConfirm: { print("\(friendName) 친구 삭제 실행") },
                    isDestructive: true //ㄷ true를 주면 버튼 레이아웃이 바뀝니다!
                )
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
    }
    .background(Color(hex: 0x191919).ignoresSafeArea())
}
