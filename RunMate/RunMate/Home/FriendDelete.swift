//
//  FriendDelete.swift
//  RunMate
//
//  Created by Jeongbin on 7/22/26.
//

import SwiftUI

struct DeleteFriendOverlay: View {
    @Binding var isPresented: Bool
    let onDelete: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture {
                    isPresented = false
                }
            
            VStack(alignment: .leading, spacing: 27) {
                VStack(alignment: .leading, spacing: 6) {
                    
                    Text("친구 삭제하기")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.white)
                    
                    Text("친구를 삭제하면 기록이 모두 초기화돼요.")
                        .font(.system(size: 14))
                        .foregroundStyle(.white)
                }
                
                HStack(spacing: 12) {
                    
                    Button {
                        onDelete()
                        isPresented = false
                    } label: {
                        Text("삭제")
                            .fontWeight(.bold)
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity)
                            .frame(height: 46)
                            .background(.white)
                            .clipShape(Capsule())
                    }
                    
                    Button {
                        isPresented = false
                    }label: {
                        Text("취소")
                            .frame(maxWidth: .infinity, minHeight: 46) // 💡 프레임을 버튼 라벨 안으로 이동!
                    }
                    .background(.gray.opacity(0.7), in: Capsule())
                    .foregroundStyle(.white)
                }
            }
            .padding(28)
            .background(Color(hex: 0x2F2F31), in: RoundedRectangle(cornerRadius: 24))
            .padding(.horizontal, 40)
        }
    }
}
