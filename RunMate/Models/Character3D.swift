//
//  Character3D.swift
//  RunMate
//
//  Created by 최정원 on 7/21/26.
//

import SwiftUI
import SceneKit

struct Character3DView: UIViewRepresentable {
    let modelName: String
    
    // 💡 각도를 degree(도) 단위로 편리하게 전달받습니다.
    // yAngle: 좌우 회전 (기본 0도. 예: 20.0 이면 오른쪽으로 슬쩍 돎, -20.0 이면 왼쪽으로 돎)
    var yAngle: Float = 0.0
    var xAngle: Float = 0.0
    var zAngle: Float = 0.0
    
    func makeUIView(context: Context) -> SCNView {
        let scnView = SCNView()
        scnView.backgroundColor = .clear
        scnView.autoenablesDefaultLighting = true
        
        if let scene = SCNScene(named: "\(modelName).usdz") ?? SCNScene(named: "\(modelName).usdc") {
            scnView.scene = scene
            
            // 1. 모델 노드 전체 각도 틀어주기 (Degree -> Radian 변환)
            let degreeToRadian = Float.pi / 180.0
            scene.rootNode.eulerAngles = SCNVector3(
                x: xAngle * degreeToRadian,
                y: yAngle * degreeToRadian,
                z: zAngle * degreeToRadian
            )
            
            // 2. 애니메이션 반복 재생
            scene.rootNode.enumerateChildNodes { (node, _) in
                for key in node.animationKeys {
                    if let player = node.animationPlayer(forKey: key) {
                        player.animation.repeatCount = .infinity
                        player.play()
                    }
                }
            }
            
            // 3. 카메라 자동 중앙 배치
            let defaultCameraNode = SCNNode()
            defaultCameraNode.camera = SCNCamera()
            defaultCameraNode.position = SCNVector3(x: 0, y: 0, z: 15)
            scene.rootNode.addChildNode(defaultCameraNode)
            scnView.defaultCameraController.pointOfView = defaultCameraNode
        }
        
        return scnView
    }
    
    func updateUIView(_ uiView: SCNView, context: Context) {
        // 실시간 각도 변경 시 반영
        let degreeToRadian = Float.pi / 180.0
        uiView.scene?.rootNode.eulerAngles = SCNVector3(
            x: xAngle * degreeToRadian,
            y: yAngle * degreeToRadian,
            z: zAngle * degreeToRadian
        )
    }
}

// Character3DView.swift (SceneKit 기반)

//import SwiftUI
//import SceneKit
//
//struct Character3DView: UIViewRepresentable {
//    let modelName: String
//    var yAngle: Float = 0.0
//    
//    // 💡 특정 부위 색상을 넘겨받을 변수 (예: [노드이름: 색상])
//    var partColors: [String: UIColor] = [:]
//    
//    func makeUIView(context: Context) -> SCNView {
//        
//        
//        let scnView = SCNView()
//        scnView.backgroundColor = .clear
//        scnView.autoenablesDefaultLighting = true // 💡 빛을 받아야 색상/음영이 나타납니다.
//        
//        if let scene = SCNScene(named: "\(modelName).usdz") ?? SCNScene(named: "\(modelName).usdc") {
//            scnView.scene = scene
//            
//            // 1. 회전 각도 적용
//            let degreeToRadian = Float.pi / 180.0
//            scene.rootNode.eulerAngles = SCNVector3(x: 0, y: yAngle * degreeToRadian, z: 0)
//            
//            // 2. 💡 특정 부위(노드) 색상 입히기
//            for (nodeName, color) in partColors {
//                // 모델 내부에서 해당 노드 이름을 재귀적으로 탐색
//                if let targetNode = scene.rootNode.childNode(withName: nodeName, recursively: true) {
//                    let material = SCNMaterial()
//                    material.diffuse.contents = color // 원하는 색상 지정
//                    // material.lightingModel = .physicallyBased // 필요시 PBR 재질감 적용
//                    
//                    targetNode.geometry?.materials = [material]
//                }
//            }
//            
//            // 3. 만약 노드 이름을 모를 때: 전체 노드의 기본 색상을 하얗게/원하는 색으로 칠하기
//            if partColors.isEmpty {
//                scene.rootNode.enumerateChildNodes { (node, _) in
//                    if let geometry = node.geometry {
//                        let material = SCNMaterial()
//                        material.diffuse.contents = UIColor.white // 회색 대신 뽀얀 하얀색으로 변경
//                        geometry.materials = [material]
//                    }
//                }
//            }
//            
//            // 4. 애니메이션 재생
//            scene.rootNode.enumerateChildNodes { (node, _) in
//                for key in node.animationKeys {
//                    if let player = node.animationPlayer(forKey: key) {
//                        player.animation.repeatCount = .infinity
//                        player.play()
//                    }
//                }
//            }
//            
//            // 5. 카메라 세팅
//            let defaultCameraNode = SCNNode()
//            defaultCameraNode.camera = SCNCamera()
//            defaultCameraNode.position = SCNVector3(x: 0, y: 0, z: 15)
//            scene.rootNode.addChildNode(defaultCameraNode)
//            scnView.defaultCameraController.pointOfView = defaultCameraNode
//            
//            scene.rootNode.enumerateChildNodes { (node, _) in
//                print("📌 노드 이름: \(node.name ?? "이름 없음")")
//            }
//        }
//        
//        return scnView
//    }
//    
//    func updateUIView(_ uiView: SCNView, context: Context) {}
//}
