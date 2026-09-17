//
//  LubeLoggerGasRecord.swift
//  tankful
//
//  Created by Jake Walker on 18/09/2026.
//

import Foundation
import TankfulDomain
import Currency

fileprivate func makeDateFormatter() -> DateFormatter {
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyy-MM-dd"
    return formatter
}

internal struct LubeLoggerGasRecord: Codable, Sendable {
    let cost: Decimal
    let date: String
//    let endingSoc: Int
//    let extraFields: [LubeLoggerExtraFields]
//    let files: [...]
    let fuelConsumed: Double
//    let fuelEconomy: Double
    let id: Int64?
    let isFillToFull: Bool
    let missedFuelUp: Bool
    let notes: String?
    let odometer: Int64
//    let startingSoc: Int
//    let tags: String
//    let vehicleId: Int
    
    init(
        _ fuelLog: FuelLog
    ) {
        if let remoteID = fuelLog.remoteID {
            self.id = Int64(remoteID)
        } else {
            self.id = nil
        }
        
        self.cost = fuelLog.cost.exactAmount
        self.date = makeDateFormatter().string(from: fuelLog.date)
        self.fuelConsumed = fuelLog.volume?.converted(to: .liters).value ?? 0
        self.isFillToFull = fuelLog.filled
        self.missedFuelUp = fuelLog.missedLast
        self.notes = fuelLog.notes
        
        if let odometerValue = fuelLog.odometer?.converted(to: .miles).value {
            self.odometer = Int64(odometerValue)
        } else {
            self.odometer = 0
        }
    }
    
    func toDomain() throws -> FuelLog {
        guard let id = self.id else {
            fatalError("Missing ID")
        }
        
        guard let date = makeDateFormatter().date(from: self.date) else {
            fatalError("Invalid date")
        }
        
        return FuelLog(
            id: UUID(),
            vehicleID: UUID(),
            date: date,
            odometer: Measurement(value: Double(self.odometer), unit: .miles),
            volume: Measurement(value: Double(self.fuelConsumed), unit: .liters),
            cost: XXX(exactAmount: self.cost),
            filled: self.isFillToFull,
            missedLast: self.missedFuelUp,
            notes: self.notes,
            remoteID: String(id),
            syncState: .synced
        )
    }
}

internal struct LubeLoggerGasRecordCreateResponse: Decodable, Sendable {
    let success: Bool
    let message: String
    let additionalData: [String: Int]
}

internal struct LubeLoggerGasRecordUpdateResponse: Decodable, Sendable {
    let success: Bool
    let message: String
}
