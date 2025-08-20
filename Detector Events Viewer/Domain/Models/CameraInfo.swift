//
//  CameraInfo.swift
//  Detector Events Viewer
//
//  Created by Assistant on 8/13/25.
//

import Foundation

public struct CameraInfo {
    public let videoSourceId: String
    public let displayName: String?
    public let displayId: String?
    public let hasDetectors: Bool
    
    public init(videoSourceId: String, displayName: String?, displayId: String?, hasDetectors: Bool) {
        self.videoSourceId = videoSourceId
        self.displayName = displayName
        self.displayId = displayId
        self.hasDetectors = hasDetectors
    }
}

