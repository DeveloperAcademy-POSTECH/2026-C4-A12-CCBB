//
//  LoopVideoPlayer.swift
//  RunMate
//
//  Created by 최정원 on 7/23/26.
//

import SwiftUI
import WatchKit
import AVFoundation

struct WatchLoopPlayerView: WKInterfaceObjectRepresentable {
    let videoName: String
    let videoExtension: String
    
    init(videoName: String, videoExtension: String = "mov") {
        self.videoName = videoName
        self.videoExtension = videoExtension
    }
    
    func makeWKInterfaceObject(context: Context) -> WKInterfaceInlineMovie {
        let movieObject = WKInterfaceInlineMovie()
        
        guard let url = Bundle.main.url(forResource: videoName, withExtension: videoExtension) else {
            print("⚠️ watchOS [에러]: 번들에서 \(videoName).\(videoExtension) 파일을 찾지 못했습니다.")
            return movieObject
        }
        
        movieObject.setMovieURL(url)
        
        // 💡 뷰가 렌더링된 뒤 비동기로 재생을 시작하도록 비동기 보장 처리
        DispatchQueue.main.async {
            movieObject.playFromBeginning()
        }
        
        // 반복 재생 처리 (영상 종료 노티피케이션)
        let observer = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: nil,
            queue: .main
        ) { _ in
            movieObject.playFromBeginning()
        }
        
        context.coordinator.observer = observer
        return movieObject
    }
    
    func updateWKInterfaceObject(_ wkInterfaceObject: WKInterfaceInlineMovie, context: Context) {
        // 필요시 갱신 로직
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator {
        var observer: NSObjectProtocol?
        deinit {
            if let observer = observer {
                NotificationCenter.default.removeObserver(observer)
            }
        }
    }
}
