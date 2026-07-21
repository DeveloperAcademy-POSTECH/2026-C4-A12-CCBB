//
//  SwiftUIView.swift
//  RunMate
//
//  Created by ZEN on 7/17/26.
//

import SwiftUI

struct RecordView: View {
    @Environment(\.dismiss) private var dismiss
    let checkpoint: Checkpoint
    
    let regions = ["서울", "수원", "전주", "여수", "부산", "도쿄", "알마티", "파리"]
    let distances = [0, 30, 190, 330, 490, 1310, 8500, 9700]

    let recordSections: [(title: String, records: [RecordEntry])] = [
        ("여수", [
            RecordEntry(day: "금요일", name: "젠", km: 7.12),
            RecordEntry(day: "수요일", name: "루크", km: 3.58),
            RecordEntry(day: "월요일", name: "루크", km: 5.46)
        ]),
        ("전주", [
            RecordEntry(day: "2026. 7. 15.", name: "젠", km: 7.12),
            RecordEntry(day: "2026. 7. 13.", name: "루크", km: 3.58),
            RecordEntry(day: "2026. 7. 9.", name: "루크", km: 5.46),
            RecordEntry(day: "2026. 7. 6.", name: "젠", km: 7.12),
            RecordEntry(day: "2026. 7. 4.", name: "루크", km: 3.58),
            RecordEntry(day: "2026. 7. 3.", name: "젠", km: 5.46)
        ]),
        ("수원", [
            RecordEntry(day: "2026. 6. 18.", name: "루크", km: 7.12),
            RecordEntry(day: "2026. 6. 16.", name: "젠", km: 3.58),
            RecordEntry(day: "2026. 6. 13.", name: "루크", km: 5.46),
            RecordEntry(day: "2026. 6. 12.", name: "젠", km: 7.12),
            RecordEntry(day: "2026. 6. 9.", name: "루크", km: 3.58),
            RecordEntry(day: "2026. 6. 3.", name: "루크", km: 5.46)
        ])
    ]

    var body: some View {
        ZStack {
            // 배경
            Image(checkpoint.bgImageName)
                .ignoresSafeArea()
            Color(hex: 000000)
                .opacity(0.2)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 0) {
                    ZStack(alignment: .top) {
                        HStack {
                            // 뒤로가기 버튼
                            Button(action: {
                                dismiss()
                            }) {
                                Image(systemName: "chevron.backward")
                                    .foregroundStyle(Color(hex: 0x000000))
                                    .frame(width: 44, height: 44)
                                    .background(
                                        Circle()
                                            .fill(Color(hex: 0xFFFFFF))
                                            .opacity(0.65)
                                            .glassEffect()
                                    )
                            }

                            Spacer()
                        }
                        .padding(.top, 66)

                        VStack {
                            Text("기록")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(.white)

                            RegionMenuView(regions: regions, distances: distances, myDistance: 20, friendDistance: 15)
                                .padding(.top, 202)
                        }
                        .padding(.top, 79)
                    }
                    .padding(.horizontal, 25)

                    VStack(spacing: 20) {
                        ForEach(recordSections, id: \.title) { section in
                            RecordCardView(title: section.title, records: section.records)
                        }
                    }
                    .padding(.horizontal, 25)
                    .padding(.top, 24)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarBackButtonHidden(true)

    }
}


    #Preview {
        RecordView(checkpoint: .seoul)
    }
