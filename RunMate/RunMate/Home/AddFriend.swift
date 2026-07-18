//
//  AddFriend.swift
//  RunMate
//
//  Created by 최정원 on 7/18/26.
//

import SwiftUI

struct AddFriend: View {
    @Binding var isPresented: Bool
    @Binding var friendCode: String
    var onRegister: () -> Void
    @FocusState private var isTextFieldFocused: Bool // 텍스트필드 자동 포커싱
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                Text("친구 등록")
                    .font(.headline).bold()
                    .foregroundColor(.white)
                
                Text("코드를 입력하세요.")
                    .font(.footnote)
                    .foregroundColor(.white)
            }
            .padding(.top, 4)
            
            TextField("", text: $friendCode, prompt: Text("코드를 입력하세요").foregroundColor(.white.opacity(0.3)))
                .font(.callout) // 코드 느낌을 살린 고정폭 서체
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .frame(height: 48)
                .background(Color.white.opacity(0.12))
                .cornerRadius(24)
                .focused($isTextFieldFocused)
                // 소문자나 오타 자동 수정 기능 방지
                .autocapitalization(.allCharacters)
                .disableAutocorrection(true)
            
            HStack(spacing: 12) {
                // 취소 버튼
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isTextFieldFocused = false
                        isPresented = false // 팝업 닫기
                    }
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
                
                // 등록 버튼
                Button(action: {
                    isTextFieldFocused = false
                    onRegister() // 부모 뷰에서 넘겨받은 실제 등록 로직 실행
                }) {
                    Text("등록")
                        .font(.callout).bold()
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(Color.white)
                        .cornerRadius(24)
                }
            }
        }
        .padding(24)
        .frame(width: 320)
        .cornerRadius(28) // 외부 큰 둥근 모서리 적용
        .onAppear {
            // 팝업이 뜨자마자 키보드가 부드럽게 올라오도록 자동 포커스 처리
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                self.isTextFieldFocused = true
            }
        }
    }
}

#Preview {
    ZStack {
        Color(hex: 0x191919).ignoresSafeArea()
        
        AddFriend(
            isPresented: .constant(true),
            friendCode: .constant("#215453"),
            onRegister: { print("등록 버튼 탭됨") }
        )
    }
}
