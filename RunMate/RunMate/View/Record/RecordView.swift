//
//  SwiftUIView.swift
//  RunMate
//
//  Created by ZEN on 7/17/26.
//

import SwiftUI

struct RecordIView: View {
    
    let myDistance: Double
    let friendDistance: Double

    
    let checkpoints = Checkpoint.allCases
    
    let regions = Checkpoint.allCases.map(\.rawValue)
    let distances = Checkpoint.allCases.map { Int($0.targetDistanceKM) }
    
    let recordSections: [(title: String, records: [RecordEntry])] = [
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
            Image(Checkpoint.currentLocation(totalDistanceKM: myDistance + friendDistance).bgImageName)
                .ignoresSafeArea()
            Color(hex: 000000)
                .opacity(0.2)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    
//                    HStack(spacing: -30) {
//                        Character3DView(modelName: "character_main_Y")
//                            .frame(height: 120)
//                            .padding(.top, 20)
//                        
//                        Character3DView(modelName: "character_main_B")
//                            .frame(height: 120)
//                            .padding(.top, 20)
//                    }
                    Image("character_two")
                        .resizable()
                        .frame(width: 180, height: 200)
                    
                    RegionMenuView(regions: regions, distances: distances, myDistance: myDistance, friendDistance: friendDistance)
                    ForEach(recordSections, id: \.title) { section in
                        RecordCardView(title: section.title, records: section.records)
                    }
                }
                .padding(.top,80)
                .padding(.bottom, 40)
                .padding(.horizontal, 25)
            }
        }
        .navigationTitle("기록")
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}
#Preview {
    RecordIView(myDistance: 30, friendDistance: 80)
}
