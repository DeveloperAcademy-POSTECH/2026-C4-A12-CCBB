//
//  MainView.swift
//  RunMate
//

import SwiftUI

struct NamebuildView: View {
    @State private var nickname: String = ""

    var body: some View {
        ZStack {
            Color(hex: 0x121212).ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                Image("character_mockup_standup")
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.bottom, 42)
                HStack {
                    Text("닉네임을 입력해주세요.")
                        .font(.system(size: 17))
                        .foregroundStyle(.white)

                    Spacer()

                    Text("\(nickname.count)/8")
                        .font(.system(size: 12))
                        .foregroundStyle(nickname.count >= 8 ? .red : Color(hex: 0xFFFFFF).opacity(0.3))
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
                //글자 제한수 8
                    .onChange(of: nickname) { _, newValue in
                        if newValue.count > 8 {
                            nickname = String(newValue.prefix(8))
                        }
                    }
            }
            .padding(.horizontal)
        }
    }
}

#Preview {
    NamebuildView()
}
