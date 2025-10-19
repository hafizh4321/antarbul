//
//  OrdersViewModel.swift
//  Antarbul
//
//  Created by Muhammad HAFIZH on 19/10/25.
//

import SwiftUI
import MapKit
import EventKit
import UserNotifications


@MainActor
class OrdersViewModel: ObservableObject {
    @Published var orders: [PetOrder] = []
    @Published var selectedTab: OrderTab = .pending
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showError = false
    @Published var successMessage: String?
    @Published var showSuccess = false
    
    private let orderService: OrderServiceProtocol
    private let calendarService: CalendarServiceProtocol
    private let notificationService: NotificationServiceProtocol
    
    init(orderService: OrderServiceProtocol = OrderService(),
         calendarService: CalendarServiceProtocol = CalendarService(),
         notificationService: NotificationServiceProtocol = NotificationService()) {
        self.orderService = orderService
        self.calendarService = calendarService
        self.notificationService = notificationService
        loadOrders()
    }
    
    var pendingOrders: [PetOrder] {
        orders.filter { $0.status == .pending }
    }
    
    var acceptedOrders: [PetOrder] {
        orders.filter { $0.status == .accepted }
    }
    
    func loadOrders() {
        orders = orderService.fetchOrders()
    }
    
    func acceptOrder(_ order: PetOrder) {
        Task {
            isLoading = true
            do {
                try await orderService.acceptOrder(order)
                
                if let index = orders.firstIndex(where: { $0.id == order.id }) {
                    orders[index].status = .accepted
                }
                
                await notificationService.notifyCustomer(
                    customerName: order.customerName,
                    message: "Your pet taxi request has been accepted!"
                )
                
                showSuccessMessage("Order accepted successfully!")
            } catch {
                showErrorMessage("Failed to accept order: \(error.localizedDescription)")
            }
            isLoading = false
        }
    }
    
    func declineOrder(_ order: PetOrder) {
        Task {
            isLoading = true
            do {
                try await orderService.declineOrder(order)
                
                orders.removeAll { $0.id == order.id }
                
                await notificationService.notifyCustomer(
                    customerName: order.customerName,
                    message: "Your pet taxi request has been declined. Please try another driver."
                )
                
                showSuccessMessage("Order declined")
            } catch {
                showErrorMessage("Failed to decline order: \(error.localizedDescription)")
            }
            isLoading = false
        }
    }
    
    func cancelOrder(_ order: PetOrder, reason: String) {
        Task {
            isLoading = true
            do {
                try await orderService.cancelOrder(order, reason: reason)
                
                if let index = orders.firstIndex(where: { $0.id == order.id }) {
                    orders[index].status = .cancelled
                    orders[index].cancelReason = reason
                }
                
                await notificationService.notifyCustomer(
                    customerName: order.customerName,
                    message: "Your order has been cancelled. Reason: \(reason)"
                )
                
                showSuccessMessage("Order cancelled successfully")
            } catch {
                showErrorMessage("Failed to cancel order: \(error.localizedDescription)")
            }
            isLoading = false
        }
    }
    
    func exportToCalendar(_ order: PetOrder) {
        Task {
            isLoading = true
            do {
                try await calendarService.addEventToCalendar(order)
                showSuccessMessage("Order added to calendar!")
            } catch {
                showErrorMessage("Failed to add to calendar: \(error.localizedDescription)")
            }
            isLoading = false
        }
    }
    
    private func showErrorMessage(_ message: String) {
        errorMessage = message
        showError = true
    }
    
    private func showSuccessMessage(_ message: String) {
        successMessage = message
        showSuccess = true
    }
}
