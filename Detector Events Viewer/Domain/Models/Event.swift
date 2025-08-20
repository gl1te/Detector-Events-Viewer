//
//  Event.swift
//  Detector Events Viewer
//
//  Created by Логунов Даниил on 8/13/25.
//
import Foundation

struct Event: Identifiable, Decodable {
    let id: String
    let name: String
    let date: Date
}


