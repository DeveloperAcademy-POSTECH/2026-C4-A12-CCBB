//
//  MainView.swift
//  RunMate
//

import SwiftUI

struct NamebuildView: View {
    @State private var nickname: String = ""
    @State private var isSaving = false
    @State private var errorMessage: String?
    
    @AppStorage("currentUserID") private var currentUserID = ""
    @Environment(\.dismiss) private var dismiss
    
    private let cloudManager = CloudKitManager()
    
    var body: some View {
        ZStack {
            Color(hex: 0x121212).ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 0) {
                Image("character_one")
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 184)
                    .padding(.bottom, 42)
                
                HStack {
                    Text("닉네임을 입력해주세요.")
                        .font(.system(size: 17))
                        .foregroundStyle(.white)
                    
                    Spacer()
                    
                    Text("\(nickname.count)/6")
                        .font(.system(size: 12))
                        .foregroundStyle(nickname.count >= 6 ? .red : Color(hex: 0xFFFFFF).opacity(0.3))
                }
                .padding(.trailing, 20)
                .padding(.bottom, 8)
                
                TextField("", text: $nickname)
                    .font(.system(size: 17))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .frame(width: 362, height: 48)
                    .background(
                        RoundedRectangle(cornerRadius: 26)
                            .fill(Color(hex: 0x848484).opacity(0.5))
                    )
                //글자 제한수 6
                    .onChange(of: nickname) { _, newValue in
                        if newValue.count > 6 {
                            nickname = String(newValue.prefix(6))
                        }
                    }
                
                Spacer()
                
                Button {
                    Task {
                        isSaving = true
                        defer { isSaving = false }
                        
                        do {
                            let newUser = try await cloudManager.createUser(
                                nickname: nickname
                            )
                            
                            currentUserID = newUser.id
                            dismiss() // 저장 성공 후 닫기
                                
                        } catch {
                            errorMessage = "유저 저장에 실패했어요."
                            print(error)
                        }
                    }
                } label: {
                    Text("완료")
                        .font(.system(size: 17))
                        .foregroundStyle(Color(hex: 0x222222))
                        .frame(width: 334, height: 52)
                        .glassEffect(.regular.tint(Color(hex: 0xFFFFFF)), in: Capsule())
                }
                .disabled(nickname.isEmpty)
                .opacity(nickname.isEmpty ? 0.4 : 1)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.bottom, 36)
            }
            .padding(.horizontal)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

#Preview {
    NamebuildView()
}
