//
//  LubeLoggerVehicle.swift
//  tankful
//
//  Created by Jake Walker on 17/09/2026.
//

import Foundation
import TankfulDomain

internal struct LubeLoggerVehicleWrite: Codable, Sendable {
    let id: Int64?
    let year: Int64
    let make: String
    let model: String
    let licensePlate: String
    let fuelType: String
    let extraFields: [LubeLoggerExtraFields]
    
    init(
        _ vehicle: Vehicle
    ) {
        if let remoteID = vehicle.remoteID {
            self.id = Int64(remoteID)
        } else {
            self.id = nil
        }
        
        self.year = vehicle.year ?? 1900
        self.make = vehicle.make ?? "Unknown"
        self.model = vehicle.model ?? "Unknown"
        self.licensePlate = "TANK-\(vehicle.id.uuidString.suffix(6).uppercased())"
        
        switch vehicle.fuelType {
        case .petrol:
            self.fuelType = "Gasoline"
        case .diesel:
            self.fuelType = "Diesel"
        }
        
        if let name = vehicle.name {
            self.extraFields = [
                .init(name: "name", value: name)
            ]
        } else {
            self.extraFields = []
        }
    }
}

internal struct LubeLoggerVehicleRead: Codable, Sendable {
    let extraFields: [LubeLoggerExtraFields]
//    let hasOdometerAdjustment: Bool
    let id: Int64
//    let imageLocation: String
    let isDiesel: Bool
    let isElectric: Bool
//    let licensePlate: String
    let make: String
//    let mapLocation: String
    let model: String
//    let odometerDifference: Int
//    let odometerMultiplier: Int
//    let odometerOptional: Bool
//    let purchaseDate: String
//    let purchasePrice: Int
//    let soldDate: String
//    let soldPrice: Int
//    let tags: [String]?
//    let useHours: Bool
//    let vehicleIdentifier: String
    let year: Int64
    
    private var name: String? {
        guard let field = self.extraFields.first(where: { $0.name == "name" }) else {
            return nil
        }
        
        return field.value
    }
    
    func toDomain() throws -> Vehicle {
        var fuelType: FuelType = .petrol
        
        if isDiesel {
            fuelType = .diesel
        }
        
        if isElectric {
            throw LubeLoggerBackend.Error.unsupportedFuelType(fuelType: "electric")
        }
        
        return Vehicle(
            id: UUID(),
            name: self.name,
            make: self.make,
            model: self.model,
            year: self.year,
            fuelType: fuelType,
            remoteID: String(id),
            syncState: .synced
        )
    }
}

internal struct LubeLoggerVehicleCreateResponse: Decodable, Sendable {
    let success: Bool
    let message: String
    let additionalData: [String: Int]
}

internal struct LubeLoggerVehicleUpdateResponse: Decodable, Sendable {
    let success: Bool
    let message: String
}
