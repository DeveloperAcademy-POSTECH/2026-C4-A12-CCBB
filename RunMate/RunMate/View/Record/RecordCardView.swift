//
//  RecordCardView.swift
//  RunMate
//

import SwiftUI

struct RecordEntry: Identifiable {
    let id = UUID()
    let day: String     // "금요일" 또는 "2026. 7. 15." 같은 날짜/요일 표시
    let name: String    // 사용자 이름
    let km: Double      // 달린 거리
}

struct RecordCardView: View {
    let title: String
    let records: [RecordEntry]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)

            Rectangle()
                .fill(Color(hex: 0xFFFFFF))
                .opacity(0.3)
                .frame(height: 1)
                .padding(.top, 18)
                .padding(.bottom, 16)

            VStack(spacing: 0) {
                ForEach(Array(records.enumerated()), id: \.offset) { index, record in
                    ZStack {
                        Text(record.name)
                            .frame(maxWidth: .infinity, alignment: .center)

                        HStack {
                            Text(record.day)
                                .frame(width: 90, alignment: .leading)

                            Spacer()

                            Text(String(format: "%.2fkm", record.km))
                        }
                    }
                    .font(.system(size: 15))
                    .foregroundColor(.white)

                    if index < records.count - 1 {
                        Rectangle()
                            .fill(Color(hex: 0xFFFFFF))
                            .opacity(0.3)
                            .frame(height: 1)
                            .padding(.top, 16)
                            .padding(.bottom, 16)
                    }
                }
            }
        }
        .padding(20)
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
    }
}

#Preview {
    ZStack {
        Color.gray.ignoresSafeArea()
        RecordCardView(
            title: "여수",
            records: [
                RecordEntry(day: "금요일", name: "젠", km: 7.12),
                RecordEntry(day: "수요일", name: "루크", km: 3.58),
                RecordEntry(day: "월요일", name: "루크", km: 5.46)
            ]
        )
        .padding(.horizontal, 20)
    }
}
