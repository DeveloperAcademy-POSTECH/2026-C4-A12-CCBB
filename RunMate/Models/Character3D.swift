//
//  Character3D.swift
//  RunMate
//
//  Created by 최정원 on 7/21/26.
//

import SwiftUI
import SceneKit

// .usdc 파일 -> 3D 노드 전환
struct Character3DView: UIViewRepresentable {
    let modelName: String // .usdc 파일명 (확장자 제외)
    
    func makeUIView(context: Context) -> SCNView {
        let scnView = SCNView()
        
        // 1. 뷰 자체를 완전 투명하게 설정 (흰색 배경 제거의 핵심)
        scnView.backgroundColor = .clear
        scnView.isOpaque = false
        
        // 2. 조명 및 카메라 조작 설정
        scnView.autoenablesDefaultLighting = true
        scnView.allowsCameraControl = true
        
        // 3. 3D Scene 불러오기
        if let url = Bundle.main.url(forResource: modelName, withExtension: "usdc"),
           let scene = try? SCNScene(url: url, options: nil) {
            
            // 4. Scene 자체의 배경도 투명 처리
            scene.background.contents = UIColor.clear
            scnView.scene = scene
        } else {
            print("⚠️ 3D 파일(\(modelName).usdc)을 불러오는 데 실패했습니다.")
        }
        
        return scnView
    }
    
    func updateUIView(_ uiView: SCNView, context: Context) {
        // 업데이트 필요 시 작성
    }
}
