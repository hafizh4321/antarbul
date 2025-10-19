//
//  SERVICES.swift
//  Antarbul
//
//  Created by Muhammad HAFIZH on 19/10/25.
//

import SwiftUI
import MapKit
import EventKit
import UserNotifications


protocol OrderServiceProtocol {
    func fetchOrders() -> [PetOrder]
    func acceptOrder(_ order: PetOrder) async throws
    func declineOrder(_ order: PetOrder) async throws
    func cancelOrder(_ order: PetOrder, reason: String) async throws
    func updateOrder(_ order: PetOrder) async throws
}

class OrderService: OrderServiceProtocol {
    func fetchOrders() -> [PetOrder] {
        // In production, this would fetch from your backend API
        return createSampleOrders()
    }
    
    func acceptOrder(_ order: PetOrder) async throws {
        // API call to backend
        print("✅ Order accepted: \(order.id)")
        try await Task.sleep(nanoseconds: 500_000_000) // Simulate network delay
    }
    
    func declineOrder(_ order: PetOrder) async throws {
        // API call to backend
        print("❌ Order declined: \(order.id)")
        try await Task.sleep(nanoseconds: 500_000_000)
    }
    
    func cancelOrder(_ order: PetOrder, reason: String) async throws {
        // API call to backend
        print("🚫 Order cancelled: \(order.id), Reason: \(reason)")
        try await Task.sleep(nanoseconds: 500_000_000)
    }
    
    func updateOrder(_ order: PetOrder) async throws {
        // API call to backend
        print("📝 Order updated: \(order.id)")
        try await Task.sleep(nanoseconds: 500_000_000)
    }
    
    private func createSampleOrders() -> [PetOrder] {
        let calendar = Calendar.current
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: Date())!
        
        return [
            PetOrder(
                customerName: "John Smith",
                phoneNumber: "+1234567890",
                petType: "Dog",
                petBreed: "Golden Retriever",
                pickupLocation: "123 Main St, Downtown",
                pickupLatitude: 37.7749,
                pickupLongitude: -122.4194,
                dropoffLocation: "456 Pet Clinic, Uptown",
                dropoffLatitude: 37.7849,
                dropoffLongitude: -122.4094,
                dateTime: calendar.date(bySettingHour: 14, minute: 30, second: 0, of: tomorrow)!,
                estimatedDuration: 25,
                status: .pending
            ),
            PetOrder(
                customerName: "Sarah Johnson",
                phoneNumber: "+1234567891",
                petType: "Cat",
                petBreed: "Persian Cat",
                pickupLocation: "789 Oak Avenue",
                pickupLatitude: 37.7649,
                pickupLongitude: -122.4294,
                dropoffLocation: "321 Vet Hospital",
                dropoffLatitude: 37.7949,
                dropoffLongitude: -122.3994,
                dateTime: calendar.date(bySettingHour: 16, minute: 0, second: 0, of: tomorrow)!,
                estimatedDuration: 18,
                status: .pending
            ),
            PetOrder(
                customerName: "Mike Chen",
                phoneNumber: "+1234567892",
                petType: "Dog",
                petBreed: "Labrador",
                pickupLocation: "555 Park Lane",
                pickupLatitude: 37.7549,
                pickupLongitude: -122.4394,
                dropoffLocation: "888 Pet Hotel",
                dropoffLatitude: 37.8049,
                dropoffLongitude: -122.3894,
                dateTime: calendar.date(bySettingHour: 10, minute: 0, second: 0, of: tomorrow)!,
                estimatedDuration: 30,
                status: .accepted
            )
        ]
    }
}

protocol CalendarServiceProtocol {
    func requestAccess() async throws -> Bool
    func addEventToCalendar(_ order: PetOrder) async throws
}

class CalendarService: CalendarServiceProtocol {
    private let eventStore = EKEventStore()
    
    func requestAccess() async throws -> Bool {
        return try await eventStore.requestFullAccessToEvents()
    }
    
    func addEventToCalendar(_ order: PetOrder) async throws {
        let granted = try await requestAccess()
        
        guard granted else {
            throw CalendarError.accessDenied
        }
        
        let event = EKEvent(eventStore: eventStore)
        event.title = "Pet Taxi: \(order.customerName) - \(order.petBreed)"
        event.startDate = order.dateTime
        event.endDate = Calendar.current.date(byAdding: .minute, value: order.estimatedDuration, to: order.dateTime)
        event.notes = """
        Customer: \(order.customerName)
        Phone: \(order.phoneNumber)
        Pet: \(order.petBreed)
        Pickup: \(order.pickupLocation)
        Drop-off: \(order.dropoffLocation)
        Duration: \(order.estimatedDuration) minutes
        """
        event.calendar = eventStore.defaultCalendarForNewEvents
        
        try eventStore.save(event, span: .thisEvent)
    }
    
    enum CalendarError: Error {
        case accessDenied
    }
}

protocol NotificationServiceProtocol {
    func requestPermission() async throws -> Bool
    func sendLocalNotification(title: String, body: String)
    func notifyCustomer(customerName: String, message: String) async
}

class NotificationService: NotificationServiceProtocol {
    private let center = UNUserNotificationCenter.current()
    
    func requestPermission() async throws -> Bool {
        return try await center.requestAuthorization(options: [.alert, .sound, .badge])
    }
    
    func sendLocalNotification(title: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        center.add(request)
    }
    
    func notifyCustomer(customerName: String, message: String) async {
        // In production, this would send notification via your backend
        print("📱 Notification sent to \(customerName): \(message)")
        
        sendLocalNotification(title: "Customer Notified", body: "Message sent to \(customerName)")
    }
}
