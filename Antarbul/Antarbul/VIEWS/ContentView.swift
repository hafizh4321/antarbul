//
//  ContentView.swift
//  Antarbul
//
//  Created by Muhammad HAFIZH on 19/10/25.
//

import SwiftUI
import MapKit
import EventKit
import UserNotifications


struct ContentView: View {
    @StateObject private var ordersViewModel = OrdersViewModel()
    @StateObject private var calendarViewModel = CalendarViewModel()
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            OrdersView(viewModel: ordersViewModel)
                .tabItem {
                    Label("Orders", systemImage: "list.clipboard")
                }
                .tag(0)
            
            CalendarView(viewModel: calendarViewModel)
                .tabItem {
                    Label("Calendar", systemImage: "calendar")
                }
                .tag(1)
                .onAppear {
                    calendarViewModel.loadOrders(ordersViewModel.orders)
                }
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
                .tag(2)
        }
        .accentColor(.blue)
    }
}

struct OrdersView: View {
    @ObservedObject var viewModel: OrdersViewModel
    @State private var selectedOrder: PetOrder?
    
    var body: some View {
        NavigationView {
            ZStack {
                VStack(spacing: 0) {
                    // Tab Selector
                    HStack(spacing: 10) {
                        TabButton(
                            title: "Pending",
                            isSelected: viewModel.selectedTab == .pending,
                            action: { viewModel.selectedTab = .pending }
                        )
                        
                        TabButton(
                            title: "Accepted",
                            isSelected: viewModel.selectedTab == .accepted,
                            action: { viewModel.selectedTab = .accepted }
                        )
                    }
                    .padding()
                    
                    // Orders List
                    ScrollView {
                        LazyVStack(spacing: 15) {
                            ForEach(filteredOrders) { order in
                                OrderCard(order: order, viewModel: viewModel)
                                    .onTapGesture {
                                        selectedOrder = order
                                    }
                            }
                        }
                        .padding()
                    }
                }
                
                if viewModel.isLoading {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                    ProgressView()
                        .scaleEffect(1.5)
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                }
            }
            .navigationTitle("My Orders")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $selectedOrder) { order in
                OrderDetailView(order: order, viewModel: viewModel)
            }
            .alert("Success", isPresented: $viewModel.showSuccess) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.successMessage ?? "")
            }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }
    
    var filteredOrders: [PetOrder] {
        switch viewModel.selectedTab {
        case .pending:
            return viewModel.pendingOrders
        case .accepted:
            return viewModel.acceptedOrders
        }
    }
}

struct TabButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(isSelected ? .white : .gray)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(isSelected ? Color.blue : Color(.systemGray6))
                .cornerRadius(10)
        }
    }
}

struct OrderCard: View {
    let order: PetOrder
    @ObservedObject var viewModel: OrdersViewModel
    
    var petEmoji: String {
        let type = order.petType.lowercased()
        if type.contains("dog") { return "🐕" }
        else if type.contains("cat") { return "🐱" }
        else if type.contains("bird") { return "🦜" }
        else if type.contains("rabbit") { return "🐰" }
        else { return "🐾" }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Text(petEmoji)
                    .font(.system(size: 24))
                    .frame(width: 44, height: 44)
                    .background(order.status.color.opacity(0.1))
                    .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(order.customerName)
                        .font(.system(size: 16, weight: .semibold))
                    Text(order.petBreed)
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Text(order.status.displayName)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(order.status.color)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(order.status.color.opacity(0.15))
                    .cornerRadius(12)
            }
            
            // Locations
            VStack(alignment: .leading, spacing: 8) {
                LocationRow(label: "From:", location: order.pickupLocation)
                LocationRow(label: "To:", location: order.dropoffLocation)
            }
            
            // Date & Time
            Text("🕐 \(DateFormatter.orderDateTime.string(from: order.dateTime)) (\(order.estimatedDuration) min)")
                .font(.system(size: 13))
                .foregroundColor(.blue)
            
            // Action Buttons
            if order.status == .pending {
                HStack(spacing: 10) {
                    ActionButton(title: "Accept", color: .green) {
                        viewModel.acceptOrder(order)
                    }
                    
                    ActionButton(title: "Decline", color: .red) {
                        viewModel.declineOrder(order)
                    }
                }
            } else if order.status == .accepted {
                HStack(spacing: 8) {
                    Button(action: {
                        viewModel.exportToCalendar(order)
                    }) {
                        Text("Add to iCal")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.blue)
                            .cornerRadius(8)
                    }
                    
                    Spacer()
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct LocationRow: View {
    let label: String
    let location: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("📍 \(label)")
                .font(.system(size: 13))
                .foregroundColor(.secondary)
            Text(location)
                .font(.system(size: 14, weight: .medium))
        }
    }
}

struct ActionButton: View {
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(color)
                .cornerRadius(8)
        }
    }
}

struct OrderDetailView: View {
    let order: PetOrder
    @ObservedObject var viewModel: OrdersViewModel
    @Environment(\.dismiss) var dismiss
    @State private var showCancelAlert = false
    @State private var cancelReason = ""
    
    var petEmoji: String {
        let type = order.petType.lowercased()
        if type.contains("dog") { return "🐕" }
        else if type.contains("cat") { return "🐱" }
        else { return "🐾" }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Customer Section
                    SectionCard(title: "CUSTOMER") {
                        HStack(spacing: 15) {
                            Text(petEmoji)
                                .font(.system(size: 32))
                                .frame(width: 60, height: 60)
                                .background(Color.orange.opacity(0.1))
                                .clipShape(Circle())
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(order.customerName)
                                    .font(.system(size: 20, weight: .semibold))
                                Text(order.petBreed)
                                    .font(.system(size: 16))
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    
                    // Trip Details
                    SectionCard(title: "TRIP DETAILS") {
                        VStack(alignment: .leading, spacing: 15) {
                            DetailRow(title: "Pickup Location", value: order.pickupLocation)
                            DetailRow(title: "Drop-off Location", value: order.dropoffLocation)
                            DetailRow(title: "Date & Time", value: DateFormatter.orderDateTimeFull.string(from: order.dateTime))
                            DetailRow(title: "Estimated Duration", value: "\(order.estimatedDuration) minutes", valueColor: .blue)
                        }
                    }
                    
                    // Contact Section
                    SectionCard(title: "CONTACT") {
                        VStack(spacing: 10) {
                            ContactButton(icon: "📱", title: "Call Customer") {
                                if let url = URL(string: "tel://\(order.phoneNumber)") {
                                    UIApplication.shared.open(url)
                                }
                            }
                            
                            ContactButton(icon: "💬", title: "Message Customer") {
                                if let url = URL(string: "sms:\(order.phoneNumber)") {
                                    UIApplication.shared.open(url)
                                }
                            }
                        }
                    }
                    
                    // Action Buttons
                    if order.status == .accepted {
                        VStack(spacing: 12) {
                            PrimaryButton(title: "Add to Calendar", color: .blue) {
                                viewModel.exportToCalendar(order)
                                dismiss()
                            }
                            
                            PrimaryButton(title: "Cancel Order", color: .red) {
                                showCancelAlert = true
                            }
                        }
                        .padding(.top, 10)
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Order Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Back") {
                        dismiss()
                    }
                }
            }
            .alert("Cancel Order", isPresented: $showCancelAlert) {
                TextField("Reason for cancellation", text: $cancelReason)
                Button("Cancel Order", role: .destructive) {
                    viewModel.cancelOrder(order, reason: cancelReason)
                    dismiss()
                }
                Button("Keep Order", role: .cancel) {}
            } message: {
                Text("Please provide a reason for canceling this order. The customer will be notified.")
            }
        }
    }
}

struct SectionCard<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.secondary)
            
            content
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .cornerRadius(12)
    }
}

struct DetailRow: View {
    let title: String
    let value: String
    var valueColor: Color = .primary
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(.secondary)
            Text(value)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(valueColor)
        }
    }
}

struct ContactButton: View {
    let icon: String
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text("\(icon) \(title)")
                    .foregroundColor(.blue)
                Spacer()
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(8)
        }
    }
}

struct PrimaryButton: View {
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(color)
                .cornerRadius(12)
        }
    }
}

struct CalendarView: View {
    @ObservedObject var viewModel: CalendarViewModel
    
    var body: some View {
        NavigationView {
            VStack {
                DatePicker("Select Date", selection: $viewModel.selectedDate, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .padding()
                
                List {
                    if viewModel.ordersForSelectedDate.isEmpty {
                        Text("No orders scheduled for this date")
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(viewModel.ordersForSelectedDate) { order in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(order.customerName)
                                        .font(.system(size: 16, weight: .semibold))
                                    Spacer()
                                    Text(DateFormatter.timeOnly.string(from: order.dateTime))
                                        .font(.system(size: 14))
                                        .foregroundColor(.blue)
                                }
                                
                                Text("\(order.pickupLocation) → \(order.dropoffLocation)")
                                    .font(.system(size: 13))
                                    .foregroundColor(.secondary)
                            }
                            .padding(.vertical, 5)
                        }
                    }
                }
            }
            .navigationTitle("Calendar")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct SettingsView: View {
    @State private var notificationsEnabled = true
    @State private var soundEnabled = true
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("NOTIFICATIONS")) {
                    Toggle("Push Notifications", isOn: $notificationsEnabled)
                    Toggle("Sound", isOn: $soundEnabled)
                }
                
                Section(header: Text("ACCOUNT")) {
                    NavigationLink(destination: Text("Profile")) {
                        Label("Profile", systemImage: "person.circle")
                    }
                    NavigationLink(destination: Text("Payment Info")) {
                        Label("Payment Info", systemImage: "creditcard")
                    }
                }
                
                Section(header: Text("SUPPORT")) {
                    NavigationLink(destination: Text("Help Center")) {
                        Label("Help Center", systemImage: "questionmark.circle")
                    }
                    NavigationLink(destination: Text("Contact Support")) {
                        Label("Contact Support", systemImage: "envelope")
                    }
                }
                
                Section {
                    Button(action: {}) {
                        Text("Log Out")
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

// MARK: - UTILITIES

extension DateFormatter {
    static let orderDateTime: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy - h:mm a"
        return formatter
    }()
    
    static let orderDateTimeFull: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy 'at' h:mm a"
        return formatter
    }()
    
    static let timeOnly: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }()
}

#Preview {
    ContentView()
}
