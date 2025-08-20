//
//  DateFormatterHelper.swift
//  Detector Events Viewer
//
//  Created by Логунов Даниил on 8/13/25.
//

import Foundation

public enum DateFormatterHelper {
    public static let jsonDecoderDateStrategy: (Decoder) throws -> Date = { decoder in
        let container = try decoder.singleValueContainer()
        let str = try container.decode(String.self)
        if let d = parseTimestamp(str) { return d }
        throw DecodingError.dataCorruptedError(in: container, debugDescription: "Cannot parse date: \(str)")
    }
    
    public static func parseTimestamp(_ s: String) -> Date? {
        let formats = [
            "yyyyMMdd'T'HHmmss.SSSSSS",
            "yyyyMMdd'T'HHmmss.SSS",
            "yyyyMMdd'T'HHmmss",
            "yyyy-MM-dd'T'HH:mm:ss.SSSZ",
            "yyyy-MM-dd'T'HH:mm:ssZ"
        ]
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US_POSIX")
        df.timeZone = TimeZone(abbreviation: "UTC")
        for f in formats {
            df.dateFormat = f
            if let d = df.date(from: s) { return d }
        }
        return nil
    }
    
    public static func formatForPath(_ date: Date) -> String {
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US_POSIX")
        df.timeZone = TimeZone(abbreviation: "UTC")
        df.dateFormat = "yyyyMMdd'T'HHmmss"
        return df.string(from: date)
    }
}
