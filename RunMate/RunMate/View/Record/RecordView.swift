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
    
    let myUser: UserData
    let friendUser: UserData
    
    let checkpoints = Checkpoint.allCases
    
    let regions = Checkpoint.allCases.map(\.rawValue)
    let distances = Checkpoint.allCases.map { Int($0.targetDistanceKM) }
    
    private var totalDistance: Double {
            myUser.totalDistanceKM + friendUser.totalDistanceKM
        }
    
    private var recordSections: [(title: String, records: [RecordEntry])] {
            // 1. 과거부터 현재까지 누적 거리를 계산해야 하므로, 가장 오래된 날짜부터(오름차순) 정렬합니다.
            let chronologicalRecords = records.sorted { $0.createdAt < $1.createdAt }
            
            var accumulatedDistance = 0.0
            var sections: [(title: String, records: [RecordEntry])] = []
            
            // 출발지(0km) 기준 지역 이름으로 초기화
            var currentRegion = Checkpoint.currentLocation(totalDistanceKM: 0).rawValue
            var currentRegionRecords: [RecordEntry] = []
            
            for record in chronologicalRecords {
                // 이번 러닝 거리를 누적
                accumulatedDistance += record.distance
                
                // 누적된 거리 기준으로 현재 어느 지역에 도달했는지 확인
                let region = Checkpoint.currentLocation(totalDistanceKM: accumulatedDistance).rawValue
                
                let entry = RecordEntry(
                    day: dateFormatter.string(from: record.createdAt),
                    name: record.userID == myUser.id ? myUser.nickname : friendUser.nickname,
                    km: record.distance
                )
                
                // 만약 방금 뛴 거리 덕분에 지역이 다음 지역으로 바뀌었다면?
                if region != currentRegion {
                    // 이전 지역까지 모아둔 기록들을 묶어서 하나의 카드(섹션)로 저장합니다.
                    if !currentRegionRecords.isEmpty {
                        // 보기 편하게 최신 기록이 위로 올라오도록 배열을 뒤집어줍니다 (.reversed())
                        sections.append((title: currentRegion, records: currentRegionRecords.reversed()))
                    }
                    // 새 지역으로 갱신하고 바구니 비우기
                    currentRegion = region
                    currentRegionRecords = [entry]
                } else {
                    // 지역이 안 바뀌었으면 같은 지역 바구니에 계속 담기
                    currentRegionRecords.append(entry)
                }
            }
            
            // 반복문이 끝난 후, 마지막으로 달리고 있던 지역의 남은 기록들도 카드(섹션)로 만들어 추가해줍니다.
            if !currentRegionRecords.isEmpty {
                sections.append((title: currentRegion, records: currentRegionRecords.reversed()))
            }
            
            // 전체 카드의 순서도 '가장 최근에 도달한 지역'이 화면 맨 위에 오도록 한 번 더 뒤집어서 반환합니다!
            return sections.reversed()
        }
    
    var body: some View {
        ZStack {
            // 배경
            Image(Checkpoint.currentLocation(totalDistanceKM: totalDistance).bgImageName)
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
                    
                    RegionMenuView(regions: regions, distances: distances,myDistance: myUser.totalDistanceKM,
                                   friendDistance: friendUser.totalDistanceKM)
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
                // 💡 꿀팁: async let을 쓰면 두 요청을 '동시에(병렬로)' 출발시킵니다.
                // 따로따로 기다리는 것보다 속도가 2배 빠릅니다!
                async let myRecords = cloudManager.fetchRunRecords(userID: myUser.id)
                async let friendRecords = cloudManager.fetchRunRecords(userID: friendUser.id)
                
                // 두 데이터가 모두 도착할 때까지 기다렸다가 배열을 합칩니다 (+)
                let combinedRecords = try await (myRecords + friendRecords)
                
                // 최신순(날짜가 더 큰 것이 앞쪽)으로 정렬해서 화면 배열에 쏙!
                records = combinedRecords.sorted { $0.createdAt > $1.createdAt }
                
            } catch {
                print("기록 불러오기 에러: \(error)")
            }
        }
    }
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy. M. d."
        return formatter
    }
    
}



//#Preview {
//    RecordIView(userID: "preview-user",friendID: "preview-friend", myDistance: 50, friendDistance: 20)
//}
