//
//  LubeLoggerBackend.swift
//  tankful
//
//  Created by Jake Walker on 17/09/2026.
//

import Foundation
import TankfulDomain

@MainActor
public final class LubeLoggerBackend: SyncBackend {
    public enum Error: Swift.Error, Equatable, Sendable, LocalizedError {
        case noRemoteID
        case unsupportedFuelType(fuelType: String)
        case badResponse
        
        public var errorDescription: String? {
            switch self {
            case .noRemoteID:
                NSLocalizedString("Local entity is missing remote ID", comment: "LubeLogger sync error")
            case .unsupportedFuelType(let fuelType):
                String(
                    format: NSLocalizedString("Unsupported fuel type %@", comment: "LubeLogger sync error; argument is a fuel type"),
                    fuelType
                )
            case .badResponse:
                NSLocalizedString("Request to LubeLogger was unsuccessful", comment: "LubeLogger sync error")
            }
        }
    }
    
    private let client: HTTPClient
    
    public init(
        client: HTTPClient,
    ) {
        self.client = client
    }
    
    public func fetchVehicles() async throws -> [Vehicle] {
        let response: [LubeLoggerVehicleRead] = try await self.client.request(
            .get,
            path: "/api/vehicles",
            headers: ["culture-invariant": "yes"]
        )
        
        return try response
            .map { try $0.toDomain() }
    }
    
    public func fetchFuelLogs(remoteVehicleID: String) async throws -> [FuelLog] {
        let response: [LubeLoggerGasRecord] = try await self.client.request(
            .get,
            path: "/api/vehicle/gasrecords",
            query: [.init(name: "vehicleId", value: remoteVehicleID)],
            headers: ["culture-invariant": "yes"]
        )
        
        return try response
            .map { try $0.toDomain() }
    }
    
    public func createVehicle(_ vehicle: Vehicle) async throws -> String {
        guard vehicle.remoteID == nil else {
            fatalError("Expected vehicle to have no remote ID")
        }
        
        let response: LubeLoggerVehicleCreateResponse = try await self.client.request(
            .post,
            path: "/api/vehicles/add",
            headers: ["culture-invariant": "yes"],
            body: LubeLoggerVehicleWrite.init(vehicle)
        )
        
        guard response.success,
              let vehicleID = response.additionalData["vehicleId"] else {
            throw Error.badResponse
        }
        
        return String(vehicleID)
    }
    
    public func updateVehicle(_ vehicle: Vehicle) async throws {
        guard vehicle.remoteID != nil else {
            fatalError("Missing remote ID")
        }
        
        let response: LubeLoggerVehicleUpdateResponse = try await self.client.request(
            .put,
            path: "/api/vehicles/update",
            headers: ["culture-invariant": "yes"],
            body: LubeLoggerVehicleWrite.init(vehicle)
        )
        
        guard response.success else {
            throw Error.badResponse
        }
    }
    
    public func deleteVehicle(remoteID: String) async throws {
        let response: LubeLoggerVehicleUpdateResponse = try await self.client.request(
            .delete,
            path: "/api/vehicles/delete",
            headers: ["culture-invariant": "yes"],
            body: ["id": Int64(remoteID)]
        )
        
        guard response.success else {
            throw Error.badResponse
        }
    }
    
    public func createFuelLog(_ log: FuelLog, remoteVehicleID: String) async throws -> String {
        guard log.remoteID == nil else {
            fatalError("Expected log to have no remote ID")
        }
        
        let response: LubeLoggerGasRecordCreateResponse = try await self.client.request(
            .post,
            path: "/api/vehicle/gasrecords/add",
            query: [.init(name: "vehicleId", value: remoteVehicleID)],
            headers: ["culture-invariant": "yes"],
            body: LubeLoggerGasRecord.init(log)
        )
        
        guard response.success,
              let recordID = response.additionalData["recordId"] else {
            throw Error.badResponse
        }
        
        return String(recordID)
    }
    
    public func updateFuelLog(_ log: FuelLog, remoteVehicleID: String) async throws {
        guard log.remoteID != nil else {
            fatalError("Missing remote ID")
        }
        
        let response: LubeLoggerGasRecordUpdateResponse = try await self.client.request(
            .put,
            path: "/api/vehicle/gasrecords/update",
            headers: ["culture-invariant": "yes"],
            body: LubeLoggerGasRecord.init(log)
        )
        
        guard response.success else {
            throw Error.badResponse
        }
    }
    
    public func deleteFuelLog(remoteID: String, remoteVehicleID: String) async throws {
        let response: LubeLoggerVehicleUpdateResponse = try await self.client.request(
            .delete,
            path: "/api/vehicle/gasrecords/delete",
            headers: ["culture-invariant": "yes"],
            body: ["id": Int64(remoteID)]
        )
        
        guard response.success else {
            throw Error.badResponse
        }
    }
}
