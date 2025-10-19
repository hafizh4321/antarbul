//
//  models.swift
//  Antarbul
//
//  Created by Muhammad HAFIZH on 19/10/25.
//

import SwiftUI
import MapKit
import EventKit
import UserNotifications

// MARK: - MODELS

struct PetOrder: Identifiable, Codable {
    let id: UUID
    var customerName: String
    var phoneNumber: String
    var petType: String
    var petBreed: String
    var pickupLocation: String
    var pickupLatitude: Double
    var pickupLongitude: Double
    var dropoffLocation: String
    var dropoffLatitude: Double
    var dropoffLongitude: Double
    var dateTime: Date
    var estimatedDuration: Int // in minutes
    var status: OrderStatus
    var createdAt: Date
    var cancelReason: String?
    
    init(id: UUID = UUID(),
         customerName: String,
         phoneNumber: String,
         petType: String,
         petBreed: String,
         pickupLocation: String,
         pickupLatitude: Double,
         pickupLongitude: Double,
         dropoffLocation: String,
         dropoffLatitude: Double,
         dropoffLongitude: Double,
         dateTime: Date,
         estimatedDuration: Int,
         status: OrderStatus,
         createdAt: Date = Date(),
         cancelReason: String? = nil) {
        self.id = id
        self.customerName = customerName
        self.phoneNumber = phoneNumber
        self.petType = petType
        self.petBreed = petBreed
        self.pickupLocation = pickupLocation
        self.pickupLatitude = pickupLatitude
        self.pickupLongitude = pickupLongitude
        self.dropoffLocation = dropoffLocation
        self.dropoffLatitude = dropoffLatitude
        self.dropoffLongitude = dropoffLongitude
        self.dateTime = dateTime
        self.estimatedDuration = estimatedDuration
        self.status = status
        self.createdAt = createdAt
        self.cancelReason = cancelReason
    }
    
    var pickupCoordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: pickupLatitude, longitude: pickupLongitude)
    }
    
    var dropoffCoordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: dropoffLatitude, longitude: dropoffLongitude)
    }
}
