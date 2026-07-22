//
//  SwiftUIView.swift
//  RunMate
//
//  Created by ZEN on 7/17/26.
//

import SwiftUI

struct RecordIView: View {
    @State private var records: [RunRecord] = []
    private let cloudManager = CloudKitManager()
    
    let userID: String
    
    let myDistance: Double
    let friendDistance: Double
    
    let checkpoints = Checkpoint.allCases
    
    let regions = Checkpoint.allCases.map(\.rawValue)
    let distances = Checkpoint.allCases.map { Int($0.targetDistanceKM) }
    
    private var recordSections: [(title: String, records: [RecordEntry])] {
            [
                (
                    title: "전체 기록",
                    records: records.map {
                        RecordEntry(
                            day: dateFormatter.string(from: $0.createdAt),
                            name: "나",
                            km: $0.distance
                        )
                    }
                )
            ]
        }
    
    var body: some View {
        ZStack {
            // 배경
            Image(Checkpoint.currentLocation(totalDistanceKM: myDistance + friendDistance).bgImageName)
                .resizable()
                .scaledToFill()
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
        .task {
            do {
                records = try await cloudManager.fetchRunRecords(userID: userID)
            } catch {
                print(error)
            }
        }
    }
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy. M. d."
        return formatter
    }
    
}



#Preview {
    RecordIView(userID: "preview-user", myDistance: 50, friendDistance: 20)
}
