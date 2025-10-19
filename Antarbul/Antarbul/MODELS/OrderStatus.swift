//
//  OrderStatus.swift
//  Antarbul
//
//  Created by Muhammad HAFIZH on 19/10/25.
//

import SwiftUI
import MapKit
import EventKit
import UserNotifications

enum OrderStatus: String, Codable {
    case pending
    case accepted
    case completed
    case cancelled
    
    var displayName: String {
        switch self {
        case .pending: return "NEW"
        case .accepted: return "ACCEPTED"
        case .completed: return "COMPLETED"
        case .cancelled: return "CANCELLED"
        }
    }
    
    var color: Color {
        switch self {
        case .pending: return .orange
        case .accepted: return .green
        case .completed: return .blue
        case .cancelled: return .gray
        }
    }
}
