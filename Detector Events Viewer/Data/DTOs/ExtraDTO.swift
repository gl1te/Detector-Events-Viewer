//
//  ExtraDTO.swift
//  Detector Events Viewer
//
//  Created by Логунов Даниил on 8/13/25.
//


struct ExtraDTO: Codable {
   
    let raw: [String: String]
    
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let dict = try container.decode([String: String].self)
        self.raw = dict
    }
}
