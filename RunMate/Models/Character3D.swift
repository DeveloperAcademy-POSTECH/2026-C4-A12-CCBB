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
//    var yAngle: Float = 0.0
//    
//    // 💡 특정 부위 색상을 넘겨받을 변수 (예: [노드이름: 색상])
//    var partColors: [String: UIColor] = [:]
//    
//    func makeUIView(context: Context) -> SCNView {
//        let scnView = SCNView()
//        scnView.backgroundColor = .clear
//        
//        if let scene = SCNScene(named: "\(modelName).usdz") ?? SCNScene(named: "\(modelName).usdc") {
//            scnView.scene = scene
//            
//            // 1. 조명 강제 추가 (회색 둔탁함 방지)
//            let ambientLight = SCNNode()
//            ambientLight.light = SCNLight()
//            ambientLight.light?.type = .ambient
//            ambientLight.light?.color = UIColor(white: 0.8, alpha: 1.0)
//            scene.rootNode.addChildNode(ambientLight)
//            
//            // 2. 회전 적용
//            let degreeToRadian = Float.pi / 180.0
//            scene.rootNode.eulerAngles = SCNVector3(x: 0, y: yAngle * degreeToRadian, z: 0)
//            
//            // 3. 특정 노드 색상 교체 (기존 Material 보존)
//            for (nodeName, color) in partColors {
//                if let targetNode = scene.rootNode.childNode(withName: nodeName, recursively: true) {
//                    // 자식 노드까지 탐색해서 색상 교체
//                    targetNode.enumerateHierarchy { (node, _) in
//                        if let materials = node.geometry?.materials {
//                            for mat in materials {
//                                mat.diffuse.contents = color
//                            }
//                        }
//                    }
//                }
//            }
//            
//            // 4. 애니메이션 무한 재생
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


// Character3DView.swift (SceneKit 기반)

import SwiftUI
import SceneKit

struct Character3DView: UIViewRepresentable {
    let modelName: String
    
    // 💡 각도를 degree(도) 단위로 제어 (x: 위아래, y: 좌우, z: 기울임)
    var xAngle: Float = 0.0
    var yAngle: Float = 0.0
    var zAngle: Float = 0.0
    
    // 💡 특정 부위 색상을 넘겨받을 변수 (예: [노드이름: 색상])
    var partColors: [String: UIColor] = [:]
    
    func makeUIView(context: Context) -> SCNView {
        let scnView = SCNView()
        scnView.backgroundColor = .clear
        
        if let scene = SCNScene(named: "\(modelName).usdz") ?? SCNScene(named: "\(modelName).usdc") {
            scnView.scene = scene
            
            // 💡 1. 조명 세팅 (3D 모델 음영 및 입체감 표현)
            scnView.autoenablesDefaultLighting = false // 자체 조명 세팅을 우선 적용
            
            // 1-1. Ambient Light (전체적인 기본 밝기 - 너무 어둡지 않게)
            let ambientLightNode = SCNNode()
            let ambientLight = SCNLight()
            ambientLight.type = .ambient
            ambientLight.color = UIColor(white: 0.6, alpha: 1.0)
            ambientLightNode.light = ambientLight
            scene.rootNode.addChildNode(ambientLightNode)
            
            // 1-2. Directional Light (입체감을 만들어주는 전면 상단 직사광)
            let directionalLightNode = SCNNode()
            let directionalLight = SCNLight()
            directionalLight.type = .directional
            directionalLight.intensity = 1000 // 빛의 강도
            directionalLight.color = UIColor.white
            directionalLightNode.light = directionalLight
            
            // 대각선 위쪽 전면에서 모델을 비추도록 배치
            directionalLightNode.position = SCNVector3(x: 5, y: 10, z: 10)
            directionalLightNode.eulerAngles = SCNVector3(
                x: -Float.pi / 4,
                y: Float.pi / 4,
                z: 0
            )
            scene.rootNode.addChildNode(directionalLightNode)
            
            // 💡 2. 회전 적용 (x, y, z 모두 대응)
            let degreeToRadian = Float.pi / 180.0
            scene.rootNode.eulerAngles = SCNVector3(
                x: xAngle * degreeToRadian,
                y: yAngle * degreeToRadian,
                z: zAngle * degreeToRadian
            )
            
            // 💡 3. 특정 노드 색상 교체 (기존 Material 보존)
            for (nodeName, color) in partColors {
                if let targetNode = scene.rootNode.childNode(withName: nodeName, recursively: true) {
                    targetNode.enumerateHierarchy { (node, _) in
                        if let materials = node.geometry?.materials {
                            for mat in materials {
                                mat.diffuse.contents = color
                            }
                        }
                    }
                }
            }
            
            // 💡 4. 애니메이션 무한 재생
            scene.rootNode.enumerateChildNodes { (node, _) in
                for key in node.animationKeys {
                    if let player = node.animationPlayer(forKey: key) {
                        player.animation.repeatCount = .infinity
                        player.play()
                    }
                }
            }
            
            // 💡 5. 카메라 세팅
            let defaultCameraNode = SCNNode()
            defaultCameraNode.camera = SCNCamera()
            defaultCameraNode.position = SCNVector3(x: 0, y: 0, z: 15)
            scene.rootNode.addChildNode(defaultCameraNode)
            scnView.defaultCameraController.pointOfView = defaultCameraNode
        }
        
        return scnView
    }
    
    func updateUIView(_ uiView: SCNView, context: Context) {
        // 💡 실시간으로 각도(yAngle 등)가 바뀔 때 뷰에 반영
        let degreeToRadian = Float.pi / 180.0
        uiView.scene?.rootNode.eulerAngles = SCNVector3(
            x: xAngle * degreeToRadian,
            y: yAngle * degreeToRadian,
            z: zAngle * degreeToRadian
        )
    }
}
