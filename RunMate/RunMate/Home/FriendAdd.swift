//
//  FriendAdd.swift
//  RunMate
//
//  Created by Jeongbin on 7/20/26.
//

import SwiftUI

struct FriendAddOverlay: View {
    @Binding var user: UserData
    @Binding var isPresented: Bool

    @State private var inviteDigits = ""
    @State private var isSaving = false
    @State private var errorMessage: String?

    @FocusState private var isCodeFocused: Bool

    private let cloudManager = CloudKitManager()

    var body: some View {
        ZStack {
            Color.black.opacity(0.55)
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("친구 등록")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.white)

                    Text("코드를 입력하세요.")
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.7))
                }

                HStack(spacing: 0) {
                    Text("#")
                        .foregroundStyle(.white)
                        .padding(.leading, 20)

                    TextField("000000", text: $inviteDigits)
                        .keyboardType(.numberPad)
                        .focused($isCodeFocused)
                        .foregroundStyle(.white)
                        .padding(.vertical, 14)
                        .padding(.trailing, 20)
                        .onChange(of: inviteDigits) { _, newValue in
                            inviteDigits = String(
                                newValue.filter(\.isNumber).prefix(6)
                            )
                        }
                }
                .background(Color.white.opacity(0.15), in: Capsule())

                if let errorMessage {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundStyle(.red)
                }

                HStack(spacing: 12) {
                    
                    Button(action: {
                        isPresented = false
                    }) {
                        Text("취소")
                            .frame(maxWidth: .infinity, minHeight: 50)
                            .foregroundStyle(.white)
                            .background(
                                Capsule().stroke(.white.opacity(0.18), lineWidth: 1)
                            )
                    }
                    Button {
                        Task {
                            isSaving = true
                            defer { isSaving = false }

                            do {
                                let updatedUser = try await cloudManager.createRoom(
                                    host: user,
                                    friendInviteCode: "#\(inviteDigits)"
                                )

                                user = updatedUser
                                isPresented = false

                            } catch let error as CloudKitError {
                                switch error {
                                case .userNotFound:
                                    errorMessage = "존재하지 않는 친구 코드예요."
                                case .cannotAddMyself:
                                    errorMessage = "내 코드는 등록할 수 없어요."
                                case .userAlreadyInRoom:
                                    errorMessage = "이미 친구 등록이 되어 있어요."
                                default:
                                    errorMessage = "친구 등록에 실패했어요."
                                }
                            } catch {
                                errorMessage = String(describing: error)
                            }
                        }
                    } label: {
                        Text("등록")
                            .frame(maxWidth: .infinity, minHeight: 50)
                            .foregroundStyle(.black)
                            .background(.white, in: Capsule())
                    }
                    .disabled(inviteDigits.count != 6 || isSaving)
                    .opacity(inviteDigits.count == 6 ? 1 : 0.45)
                }
            }
            .padding(28)
            .background(Color(hex: 0x1D1D1D), in: RoundedRectangle(cornerRadius: 24))
            .padding(.horizontal, 40)
        }
        .onAppear {
            isCodeFocused = true
        }
    }
}
