//
//  Character3D.swift
//  RunMate
//
//  Created by 최정원 on 7/21/26.
//

//import SwiftUI
//import SceneKit
//
//struct Character3DView: UIViewRepresentable {
//    let modelName: String
//    
//    // 💡 각도를 degree(도) 단위로 편리하게 전달받습니다.
//    // yAngle: 좌우 회전 (기본 0도. 예: 20.0 이면 오른쪽으로 슬쩍 돎, -20.0 이면 왼쪽으로 돎)
//    var yAngle: Float = 0.0
//    var xAngle: Float = 0.0
//    var zAngle: Float = 0.0
//    
//    func makeUIView(context: Context) -> SCNView {
//        let scnView = SCNView()
//        scnView.backgroundColor = .clear
//        scnView.autoenablesDefaultLighting = true
//        
//        if let scene = SCNScene(named: "\(modelName).usdz") ?? SCNScene(named: "\(modelName).usdc") {
//            scnView.scene = scene
//            
//            // 1. 모델 노드 전체 각도 틀어주기 (Degree -> Radian 변환)
//            let degreeToRadian = Float.pi / 180.0
//            scene.rootNode.eulerAngles = SCNVector3(
//                x: xAngle * degreeToRadian,
//                y: yAngle * degreeToRadian,
//                z: zAngle * degreeToRadian
//            )
//            
//            // 2. 애니메이션 반복 재생
//            scene.rootNode.enumerateChildNodes { (node, _) in
//                for key in node.animationKeys {
//                    if let player = node.animationPlayer(forKey: key) {
//                        player.animation.repeatCount = .infinity
//                        player.play()
//                    }
//                }
//            }
//            
//            // 3. 카메라 자동 중앙 배치
//            let defaultCameraNode = SCNNode()
//            defaultCameraNode.camera = SCNCamera()
//            defaultCameraNode.position = SCNVector3(x: 0, y: 0, z: 15)
//            scene.rootNode.addChildNode(defaultCameraNode)
//            scnView.defaultCameraController.pointOfView = defaultCameraNode
//        }
//        
//        return scnView
//    }
//    
//    func updateUIView(_ uiView: SCNView, context: Context) {
//        // 실시간 각도 변경 시 반영
//        let degreeToRadian = Float.pi / 180.0
//        uiView.scene?.rootNode.eulerAngles = SCNVector3(
//            x: xAngle * degreeToRadian,
//            y: yAngle * degreeToRadian,
//            z: zAngle * degreeToRadian
//        )
//    }
//}

// Character3DView.swift (SceneKit 기반)

import SwiftUI
import SceneKit

struct Character3DView: UIViewRepresentable {
    let modelName: String
    var yAngle: Float = 0.0
    
    // 💡 특정 부위 색상을 넘겨받을 변수 (예: [노드이름: 색상])
    var partColors: [String: UIColor] = [:]
    
    func makeUIView(context: Context) -> SCNView {
        let scnView = SCNView()
        scnView.backgroundColor = .clear
        
        if let scene = SCNScene(named: "\(modelName).usdz") ?? SCNScene(named: "\(modelName).usdc") {
            scnView.scene = scene
            
            // 1. 조명 강제 추가 (회색 둔탁함 방지)
            let ambientLight = SCNNode()
            ambientLight.light = SCNLight()
            ambientLight.light?.type = .ambient
            ambientLight.light?.color = UIColor(white: 0.8, alpha: 1.0)
            scene.rootNode.addChildNode(ambientLight)
            
            // 2. 회전 적용
            let degreeToRadian = Float.pi / 180.0
            scene.rootNode.eulerAngles = SCNVector3(x: 0, y: yAngle * degreeToRadian, z: 0)
            
            // 3. 특정 노드 색상 교체 (기존 Material 보존)
            for (nodeName, color) in partColors {
                if let targetNode = scene.rootNode.childNode(withName: nodeName, recursively: true) {
                    // 자식 노드까지 탐색해서 색상 교체
                    targetNode.enumerateHierarchy { (node, _) in
                        if let materials = node.geometry?.materials {
                            for mat in materials {
                                mat.diffuse.contents = color
                            }
                        }
                    }
                }
            }
            
            // 4. 애니메이션 무한 재생
            scene.rootNode.enumerateChildNodes { (node, _) in
                for key in node.animationKeys {
                    if let player = node.animationPlayer(forKey: key) {
                        player.animation.repeatCount = .infinity
                        player.play()
                    }
                }
            }
            
            // 5. 카메라 세팅
            let defaultCameraNode = SCNNode()
            defaultCameraNode.camera = SCNCamera()
            defaultCameraNode.position = SCNVector3(x: 0, y: 0, z: 15)
            scene.rootNode.addChildNode(defaultCameraNode)
            scnView.defaultCameraController.pointOfView = defaultCameraNode
            
            scene.rootNode.enumerateChildNodes { (node, _) in
                print("📌 노드 이름: \(node.name ?? "이름 없음")")
            }
        }
        
        return scnView
    }
    
    func updateUIView(_ uiView: SCNView, context: Context) {}
}


