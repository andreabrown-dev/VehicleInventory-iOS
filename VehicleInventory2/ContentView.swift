import SwiftUI

extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content
    ) -> some View {
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}

struct Vehicle: Identifiable {
    let id = UUID()
    var vehicleId: String
    var model: String
    var price: String
    var timestamp: Date = Date()
}

struct ContentView: View {
    @State private var vehicles: [Vehicle] = [
        Vehicle(vehicleId: "V1001", model: "F-150 Lightning", price: "$35,000"),
        Vehicle(vehicleId: "V1002", model: "Mustang Mach-E", price: "$45,000"),
        Vehicle(vehicleId: "V1003", model: "Explorer", price: "$40,000")
    ]
    
    @State private var newId = ""
    @State private var newModel = ""
    @State private var newPrice = ""
    @State private var showConfetti = false
    @State private var selectedVehicle: Vehicle?
    @State private var showVehicleDetail = false
    @State private var showAddVehicleSheet = false
    
    var totalValue: String {
        let total = vehicles.reduce(0) { sum, vehicle in
            // Extract just the dollar amount without cents
            let numericPart = vehicle.price
                .replacingOccurrences(of: "$", with: "")
                .replacingOccurrences(of: ",", with: "")
            if let dotRange = numericPart.range(of: ".") {
                let dollarsOnly = numericPart[..<dotRange.lowerBound]
                return sum + (Int(dollarsOnly) ?? 0)
            } else {
                return sum + (Int(numericPart) ?? 0)
            }
        }
        return formatCurrency(total)
    }
    
    var vehicleCount: String {
        "\(vehicles.count)"
    }
    
    private func formatCurrency(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = "$"
        return formatter.string(from: NSNumber(value: value)) ?? "$\(value)"
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // BACKGROUND
                LinearGradient(
                    gradient: Gradient(colors: [Color(.systemGray6), Color(.systemBackground)]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // CLEAN HEADER - INTEGRATED AND BALANCED
                    ZStack {
                        LinearGradient(
                            gradient: Gradient(colors: [.blue, .purple]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        .ignoresSafeArea(edges: .top)
                        
                        VStack(spacing: 16) {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Vehicle Inventory")
                                        .font(.system(size: 24, weight: .black, design: .rounded))
                                        .foregroundColor(.white)
                                    
                                    Text("Annie B Manufacturing")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.8))
                                    
                                    // TOTAL INTEGRATED WITH TITLE
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Total Value")
                                            .font(.caption)
                                            .fontWeight(.medium)
                                            .foregroundColor(.white.opacity(0.9))
                                        Text(totalValue)
                                            .font(.system(size: 28, weight: .black, design: .rounded))
                                            .foregroundColor(.white)
                                    }
                                    .padding(.top, 4)
                                }
                                
                                Spacer()
                                
                                VStack(alignment: .trailing, spacing: 8) {
                                    // ADD BUTTON
                                    Button(action: {
                                        showAddVehicleSheet = true
                                    }) {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.title2)
                                            .foregroundColor(.white)
                                            .padding(8)
                                            .background(Color.white.opacity(0.2))
                                            .clipShape(Circle())
                                    }
                                    
                                    Text("\(vehicles.count)")
                                        .font(.title2)
                                        .fontWeight(.black)
                                        .foregroundColor(.white)
                                    
                                    Text("vehicles")
                                        .font(.caption2)
                                        .foregroundColor(.white.opacity(0.8))
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 60)
                    }
                    .frame(height: 160)
                    
                    // MAIN CONTENT
                    ScrollView {
                        VStack(spacing: 0) {
                            // CLEAR SECTION HEADER - SEPARATED FROM MAIN HEADER
                            VStack(spacing: 0) {
                                // SEPARATOR LINE
                                Rectangle()
                                    .fill(Color.gray.opacity(0.2))
                                    .frame(height: 1)
                                
                                HStack {
                                    Text("PRODUCTION LINE")
                                        .font(.headline)
                                        .fontWeight(.heavy)
                                        .foregroundColor(.secondary)
                                        .textCase(.uppercase)
                                    
                                    Spacer()
                                    
                                    Text("Latest First")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding(.horizontal)
                                .padding(.vertical, 12)
                                .background(Color(.systemBackground))
                            }
                            
                            // VEHICLE CARDS
                            LazyVStack(spacing: 16) {
                                ForEach(vehicles.reversed()) { vehicle in
                                    VehicleCard(vehicle: vehicle)
                                        .onTapGesture {
                                            selectedVehicle = vehicle
                                            showVehicleDetail = true
                                        }
                                        .contextMenu {
                                            Button(role: .destructive, action: {
                                                if let index = vehicles.firstIndex(where: { $0.id == vehicle.id }) {
                                                    vehicles.remove(at: index)
                                                }
                                            }) {
                                                Label("Remove Vehicle", systemImage: "trash")
                                            }
                                        }
                                }
                            }
                            .padding(.horizontal)
                            .padding(.vertical)
                        }
                    }
                    
                    // STICKY BOTTOM BAR
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Total Inventory")
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(.secondary)
                            Text(totalValue)
                                .font(.title3)
                                .fontWeight(.black)
                                .foregroundColor(.green)
                        }
                        
                        Spacer()
                        
                        Button(action: {
                            showAddVehicleSheet = true
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: "plus.circle.fill")
                                Text("Add Vehicle")
                                    .fontWeight(.semibold)
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [.blue, .purple]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(12)
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.systemBackground))
                            .shadow(color: .black.opacity(0.1), radius: 5, y: -2)
                    )
                    .padding()
                }
                
                // CONFETTI EFFECT
                if showConfetti {
                    GeometryReader { geometry in
                        ConfettiView(screenSize: geometry.size)
                            .transition(.opacity)
                    }
                }
            }
        }
        .sheet(isPresented: $showVehicleDetail) {
            if let vehicle = selectedVehicle {
                VehicleDetailView(vehicle: vehicle)
            }
        }
        .sheet(isPresented: $showAddVehicleSheet) {
            AddVehicleView(vehicles: $vehicles, showConfetti: $showConfetti)
        }
    }
}

// ADD VEHICLE SHEET
struct AddVehicleView: View {
    @Binding var vehicles: [Vehicle]
    @Binding var showConfetti: Bool
    @Environment(\.dismiss) private var dismiss
    
    @State private var newId = ""
    @State private var newModel = ""
    @State private var newPrice = ""
    
    private func formatCurrency(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = "$"
        return formatter.string(from: NSNumber(value: value)) ?? "$\(value)"
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 25) {
                    // HERO SECTION
                    VStack(spacing: 12) {
                        Image(systemName: "car.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.blue)
                            .padding()
                            .background(Color.blue.opacity(0.1))
                            .clipShape(Circle())
                        
                        Text("Add New Vehicle")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Enter the vehicle details below")
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 20)
                    
                    // FORM FIELDS
                    VStack(spacing: 20) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Vehicle ID")
                                .font(.headline)
                                .foregroundColor(.primary)
                            
                            TextField("", text: $newId)
                                .placeholder(when: newId.isEmpty) {
                                    Text("V1004, V1005, etc.")
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(.systemGray6))
                                )
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Model")
                                .font(.headline)
                                .foregroundColor(.primary)
                            
                            TextField("", text: $newModel)
                                .placeholder(when: newModel.isEmpty) {
                                    Text("Mustang, Explorer, etc.")
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(.systemGray6))
                                )
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Price")
                                .font(.headline)
                                .foregroundColor(.primary)
                            
                            TextField("", text: $newPrice)
                                .placeholder(when: newPrice.isEmpty) {
                                    Text("35000, 45000, etc.")
                                        .foregroundColor(.gray)
                                }
                                .keyboardType(.numberPad)
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(.systemGray6))
                                )
                        }
                    }
                    
                    // ADD BUTTON
                    Button(action: {
                        let formattedPrice: String
                        if let priceValue = Int(newPrice) {
                            formattedPrice = formatCurrency(priceValue)
                        } else {
                            formattedPrice = "$\(newPrice)"
                        }
                        
                        let newVehicle = Vehicle(
                            vehicleId: newId.uppercased(),
                            model: newModel,
                            price: formattedPrice
                        )
                        
                        vehicles.append(newVehicle)
                        
                        // CELEBRATION
                        withAnimation(.spring()) {
                            showConfetti = true
                        }
                        
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            withAnimation {
                                showConfetti = false
                            }
                        }
                        
                        dismiss()
                    }) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text("Add Vehicle to Inventory")
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [.green, .blue]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(15)
                        .shadow(color: .green.opacity(0.3), radius: 5, y: 3)
                    }
                    .disabled(newId.isEmpty || newModel.isEmpty || newPrice.isEmpty)
                    .opacity(newId.isEmpty || newModel.isEmpty || newPrice.isEmpty ? 0.6 : 1.0)
                    .padding(.top, 10)
                }
                .padding(.horizontal, 25)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// VEHICLE CARD
struct VehicleCard: View {
    let vehicle: Vehicle
    
    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [.blue, .purple]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)
                
                Image(systemName: "car.fill")
                    .font(.title2)
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(vehicle.vehicleId)
                        .font(.headline)
                        .fontWeight(.black)
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    Text(vehicle.price)
                        .font(.title3)
                        .fontWeight(.heavy)
                        .foregroundColor(.green)
                }
                
                Text(vehicle.model)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.secondary)
                
                HStack {
                    Label("IN PRODUCTION", systemImage: "gear")
                        .font(.system(size: 10, weight: .black))
                        .foregroundColor(.orange)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Color.orange.opacity(0.2)))
                    
                    Spacer()
                    
                    Text(vehicle.timestamp, style: .time)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
    }
}

// VEHICLE DETAIL VIEW
struct VehicleDetailView: View {
    let vehicle: Vehicle
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 25) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [.blue, .purple]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 120, height: 120)
                        
                        Image(systemName: "car.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.white)
                    }
                    .padding(.top, 30)
                    
                    VStack(spacing: 8) {
                        Text(vehicle.vehicleId)
                            .font(.largeTitle)
                            .fontWeight(.black)
                        
                        Text(vehicle.model)
                            .font(.title2)
                            .foregroundColor(.secondary)
                        
                        Text(vehicle.price)
                            .font(.system(size: 42, weight: .black, design: .rounded))
                            .foregroundColor(.green)
                            .padding(.top, 8)
                    }
                    
                    HStack {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("IN PRODUCTION", systemImage: "gear")
                                .font(.headline)
                                .foregroundColor(.orange)
                            
                            Text("Assembly Line Status")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            ProgressView(value: 0.7)
                                .tint(.blue)
                            
                            Text("70% Complete • ETA: 2 days")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.orange.opacity(0.1))
                    )
                    .padding(.horizontal)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// CONFETTI VIEW
struct ConfettiView: View {
    let screenSize: CGSize
    @State private var animate = false
    
    var body: some View {
        ZStack {
            ForEach(0..<50, id: \.self) { _ in
                Circle()
                    .fill([Color.red, .blue, .green, .yellow, .purple, .orange].randomElement()!)
                    .frame(width: CGFloat.random(in: 5...10), height: CGFloat.random(in: 5...10))
                    .position(
                        x: CGFloat.random(in: 0...screenSize.width),
                        y: animate ? screenSize.height + 100 : -100
                    )
                    .animation(
                        Animation.interpolatingSpring(stiffness: 30, damping: 5)
                            .repeatCount(1, autoreverses: false)
                            .speed(Double.random(in: 0.5...1.5)),
                        value: animate
                    )
            }
        }
        .onAppear {
            animate = true
        }
        .allowsHitTesting(false)
    }
}

#Preview {
    ContentView()
}
