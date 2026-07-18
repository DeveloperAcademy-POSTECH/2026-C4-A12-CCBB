//
//  RunMateAlert_Big.swift
//  RunMate
//
//  Created by 최정원 on 7/18/26.
//

import SwiftUI

// 친구 등록 팝업 / 내 정보 수정 팝업으로 재사용하기 위한 컴포넌트
struct RunMateAlert_Big<HeaderContent: View, InputContent: View>: View {
    @Binding var isPresented: Bool
    
    // 버튼 텍스트 및 액션
    let confirmButtonTitle: String
    var onConfirm: () -> Void
    
    //  상단 텍스트 영역과 중간 입력창 영역을 동적으로 주입받음
    @ViewBuilder let header: HeaderContent
    @ViewBuilder let inputField: InputContent
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            
            // 1. 상단 헤더 영역 (제목, 설명 또는 내 코드 정보)
            header
            
            // 2. 중간 입력창 영역 (텍스트필드)
            inputField
            
            // 3. 하단 버튼 영역 (취소 / 확인)
            HStack(spacing: 12) {
                // 취소 버튼 (디자인 공통)
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isPresented = false
                    }
                }) {
                    Text("취소")
                        .font(.callout)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .cornerRadius(24)
                }
                .buttonStyle(.glass)
                
                // 우측 액션 버튼 (등록 / 변경 등)
                Button(action: {
                    onConfirm()
                }) {
                    Text(confirmButtonTitle)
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
        .background(Color(red: 0.18, green: 0.18, blue: 0.19))
        .cornerRadius(28)
    }
}

#Preview {
    ScrollView {
        VStack(spacing: 40) {
            
            // 케이스 A: 친구 등록 팝업 프리뷰
            VStack(alignment: .leading) {
                Text("Case A: 친구 등록")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .padding(.leading, 4)
                
                RunMateAlert_Big(
                    isPresented: .constant(true),
                    confirmButtonTitle: "등록",
                    onConfirm: { print("친구 등록 완료") },
                    header: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("친구 등록")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                            Text("코드를 입력하세요.")
                                .font(.system(size: 14, weight: .regular))
                                .foregroundColor(.white.opacity(0.7))
                        }
                    },
                    inputField: {
                        TextField("", text: .constant("#215453"))
                            .font(.system(size: 16, weight: .medium, design: .monospaced))
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .frame(height: 48)
                            .background(Color.white.opacity(0.12))
                            .cornerRadius(24)
                    }
                )
            }
            
            // 케이스 B: 내 정보 수정 팝업 프리뷰
            VStack(alignment: .leading) {
                Text("Case B: 내 정보 수정")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .padding(.leading, 4)
                
                RunMateAlert_Big(
                    isPresented: .constant(true),
                    confirmButtonTitle: "변경",
                    onConfirm: { print("닉네임 변경 완료") },
                    header: {
                        VStack(alignment: .leading, spacing: 14) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("내 코드")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                Text("#297029")
                                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                                    .foregroundColor(Color(hex: 0xC4F135)) // 포인트 연두색 컬러칩
                            }
                            
                            Text("닉네임 변경하기")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                        }
                    },
                    inputField: {
                        TextField("", text: .constant("루크"))
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .frame(height: 48)
                            .background(Color.white.opacity(0.12))
                            .cornerRadius(24)
                    }
                )
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
    }
    .background(Color(hex: 0x191919).ignoresSafeArea())
}


// 친구 등록 팝업으로 재사용할 때, 이거 복붙해서 쓰기
//RunMateAlert_Big(
//    isPresented: $showAddFriend,
//    confirmButtonTitle: "등록",
//    onConfirm: { /* 친구 등록 로직 */ },
//    header: {
//        // 왼쪽 화면 전용 헤더
//        VStack(alignment: .leading, spacing: 6) {
//            Text("친구 등록")
//                .font(.system(size: 18, weight: .bold))
//                .foregroundColor(.white)
//            Text("코드를 입력하세요.")
//                .font(.system(size: 14, weight: .regular))
//                .foregroundColor(.white.opacity(0.7))
//        }
//    },
//    inputField: {
//        // 공통 입력창 스타일
//        TextField("", text: $friendCode, prompt: Text("#215453").foregroundColor(.white.opacity(0.3)))
//            .font(.system(size: 16, weight: .medium, design: .monospaced))
//            .foregroundColor(.white)
//            .padding(.horizontal, 16)
//            .frame(height: 48)
//            .background(Color.white.opacity(0.12))
//            .cornerRadius(24)
//    }
//)

// 내 정보 수정 팝업, 이거 복붙해서 수정해서 쓰기
//RunMateAlert(
//    isPresented: $showEditProfile,
//    confirmButtonTitle: "변경",
//    onConfirm: { /* 닉네임 변경 로직 */ },
//    header: {
//        // 오른쪽 화면 전용 헤더 (내 코드 표시 포함)
//        VStack(alignment: .leading, spacing: 14) {
//            VStack(alignment: .leading, spacing: 4) {
//                Text("내 코드")
//                    .font(.callout).bold()
//                    .foregroundColor(.white)
//                Text("#297029")
//                    .font(.footnote)
//                    .foregroundColor(Color(hex: 0xC4F135)) // 포인트 연두색 컬러칩 적용
//            }
//            
//            Text("닉네임 변경하기")
//                .font(.callout).bold()
//                .foregroundColor(.white)
//        }
//    },
//    inputField: {
//        // 공통 입력창 스타일
//        TextField("", text: $nickname, prompt: Text("루크").foregroundColor(.white.opacity(0.3)))
//            .font(.callout)
//            .foregroundColor(.white)
//            .padding(.horizontal, 16)
//            .frame(height: 48)
//            .background(Color.white.opacity(0.12))
//            .cornerRadius(24)
//    }
//)
