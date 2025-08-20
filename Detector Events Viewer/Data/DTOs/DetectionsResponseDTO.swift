//
//  DetectionsResponseDTO.swift
//  Detector Events Viewer
//
//  Created by Логунов Даниил on 8/13/25.
//
import Foundation

struct DetectionsResponseDTO: Decodable {
    let events: [DetectionEventDTO]
    let more: Bool?
}
