//
//  CalendarViewModel.swift
//  Antarbul
//
//  Created by Muhammad HAFIZH on 19/10/25.
//

import SwiftUI
import MapKit
import EventKit
import UserNotifications

@MainActor
class CalendarViewModel: ObservableObject {
    @Published var selectedDate = Date()
    @Published var orders: [PetOrder] = []
    
    var ordersForSelectedDate: [PetOrder] {
        orders.filter { order in
            Calendar.current.isDate(order.dateTime, inSameDayAs: selectedDate) &&
            order.status == .accepted
        }
    }
    
    func loadOrders(_ orders: [PetOrder]) {
        self.orders = orders
    }
}
