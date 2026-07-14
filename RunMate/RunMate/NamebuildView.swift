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
                Image(" character")
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.bottom, 42)
                Text("닉네임을 입력해주세요.")
                    .font(.system(size: 17))
                    .foregroundStyle(.white)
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
            }
            .padding(.horizontal)
        }
    }
}

#Preview {
    NamebuildView()
}
