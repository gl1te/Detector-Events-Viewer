//
//  FramesResponseDTO.swift
//  Detector Events Viewer
//
//  Created by Логунов Даниил on 8/13/25.
//


struct FramesResponseDTO: Codable {
    let frames: [String]
    let more: Bool
}