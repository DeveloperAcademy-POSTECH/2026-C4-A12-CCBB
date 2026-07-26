//
//  RegionMenuView.swift
//  RunMate
//

import SwiftUI

struct CircleXPreferenceKey: PreferenceKey {
    static var defaultValue: [Int: CGFloat] = [:]
    static func reduce(value: inout [Int: CGFloat], nextValue: () -> [Int: CGFloat]) {
        value.merge(nextValue()) { _, new in new }
    }
}

struct RegionMenuView: View {
    let regions: [String]
    let distances: [Int]
    let myDistance: Double
    let friendDistance: Double

    @State private var circleXPositions: [Int: CGFloat] = [:]

    // 내 거리 + 친구 거리를 합친 총 이동 거리
    private var totalDistance: Double {
        myDistance + friendDistance
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            // 지역박스 안의 선
            ZStack(alignment: .leading) {
                // 선의 시작과 끝을 정해주는 코드
                if let start = circleXPositions[0],
                   let end = circleXPositions[regions.count - 1] {
                    Rectangle()
                        .fill(Color(hex: 0xFFFFFF))
                        .frame(width: end - start, height: 1)
                        .offset(x: start)
                }
                // 도시를 하나씩 만들어주는 반복문
                HStack(spacing: 40) {
                    // 도시와 km를 한쌍으로 묶어줌
                    ForEach(Array(zip(regions, distances).enumerated()), id: \.offset) { item in
                        let index = item.offset
                        let (region, km) = item.element
                        VStack(spacing: 16) {
                            Text(region)
                                .font(.system(size: 14))
                                .foregroundColor(.white)

                            Circle()
                                .fill(Double(km) <= totalDistance ? Color(hex: 0xB4E55A) : Color(hex: 0xFFFFFF))
                                .frame(width: 14, height: 14)
                                .background(
                                    // 원의 위치를 알려줌
                                    GeometryReader { proxy in
                                        Color.clear
                                            .preference(
                                                key: CircleXPreferenceKey.self,
                                                value: [index: proxy.frame(in: .named("timeline")).midX]
                                            )
                                    }
                                )

                            Text("\(km)km")
                                .font(.system(size: 14))
                                .foregroundColor(.white)
                        }
                    }
                }
            }
            //원의 시작점을 알려줌
            .coordinateSpace(name: "timeline")
            // 각 원의 위치를 저장해주는 코드
            .onPreferenceChange(CircleXPreferenceKey.self) { value in
                circleXPositions = value
            }
            .padding(.horizontal, 20)
        }
        .frame(width: 362, height: 139)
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
        RegionMenuView(
            regions: ["서울", "사하라 사막", "마추픽추", "파묵칼레","핑크 샌드 비치", "우유니 사막", "아이슬란드", "남극기지"],
            distances: [0, 30, 190, 330, 490, 1310, 8500, 9700],
            myDistance: 200,
            friendDistance: 100
        )
    }
}
