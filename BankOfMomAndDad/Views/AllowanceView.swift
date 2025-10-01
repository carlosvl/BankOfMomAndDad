import SwiftUI

struct AllowanceView: View {
    let child: Child
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.presentationMode) var presentationMode
    
    @State private var amount = ""
    @State private var selectedDay = 0
    @State private var isActive = true
    
    private let dayOptions = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
    
    // Get existing allowance if any
    private var existingAllowance: Allowance? {
        child.allowancesArray.first
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Allowance Settings")) {
                    Toggle("Enable Weekly Allowance", isOn: $isActive)
                    
                    if isActive {
                        TextField("Amount", text: $amount)
                            .keyboardType(.decimalPad)
                            .placeholder(when: amount.isEmpty) {
                                Text("$0.00")
                                    .foregroundColor(.gray)
                            }
                        
                        Picker("Day of Week", selection: $selectedDay) {
                            ForEach(0..<dayOptions.count, id: \.self) { index in
                                Text(dayOptions[index]).tag(index)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                    }
                }
                
                if let allowance = existingAllowance {
                    Section(header: Text("Current Allowance")) {
                        HStack {
                            Text("Amount")
                            Spacer()
                            Text(allowance.formattedAmount)
                                .foregroundColor(.secondary)
                        }
                        
                        HStack {
                            Text("Day")
                            Spacer()
                            Text(allowance.dayOfWeekString)
                                .foregroundColor(.secondary)
                        }
                        
                        HStack {
                            Text("Status")
                            Spacer()
                            Text(allowance.isActive ? "Active" : "Inactive")
                                .foregroundColor(allowance.isActive ? .green : .red)
                        }
                        
                        if let lastProcessed = allowance.lastProcessed {
                            HStack {
                                Text("Last Processed")
                                Spacer()
                                Text(formattedDate(lastProcessed))
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        if allowance.isReadyForProcessing {
                            HStack {
                                Text("Next Payment")
                                Spacer()
                                Text("Ready Now!")
                                    .foregroundColor(.green)
                                    .fontWeight(.semibold)
                            }
                        }
                    }
                }
                
                Section(footer: Text("Allowances are automatically deposited into the main account on the selected day each week.")) {
                    EmptyView()
                }
                
                if existingAllowance != nil {
                    Section {
                        Button("Process Allowance Now") {
                            processAllowanceNow()
                        }
                        .disabled(!(existingAllowance?.isReadyForProcessing ?? false))
                        
                        Button("Delete Allowance") {
                            deleteAllowance()
                        }
                        .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Manage Allowance")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveAllowance()
                    }
                    .disabled(!canSaveAllowance)
                }
            }
        }
        .onAppear {
            if let allowance = existingAllowance {
                amount = String(allowance.amount)
                selectedDay = Int(allowance.dayOfWeek)
                isActive = allowance.isActive
            }
        }
    }
    
    private var canSaveAllowance: Bool {
        if !isActive {
            return true // Can always disable allowance
        }
        
        guard let amountValue = Double(amount), amountValue > 0 else {
            return false
        }
        
        return true
    }
    
    private func saveAllowance() {
        if let existingAllowance = existingAllowance {
            // Update existing allowance
            existingAllowance.amount = Double(amount) ?? 0.0
            existingAllowance.dayOfWeek = Int16(selectedDay)
            existingAllowance.isActive = isActive
        } else if isActive, let amountValue = Double(amount), amountValue > 0 {
            // Create new allowance
            let allowance = Allowance(context: viewContext)
            allowance.id = UUID()
            allowance.amount = amountValue
            allowance.dayOfWeek = Int16(selectedDay)
            allowance.isActive = isActive
            allowance.child = child
        }
        
        do {
            try viewContext.save()
            presentationMode.wrappedValue.dismiss()
        } catch {
            print("Error saving allowance: \(error)")
        }
    }
    
    private func processAllowanceNow() {
        guard let allowance = existingAllowance,
              let mainAccount = child.mainAccount else {
            return
        }
        
        // Add allowance to main account
        mainAccount.balance += allowance.amount
        allowance.lastProcessed = Date()
        
        // Create transaction record
        let transaction = Transaction(context: viewContext)
        transaction.id = UUID()
        transaction.amount = allowance.amount
        transaction.type = "allowance"
        transaction.note = "Weekly allowance (manual)"
        transaction.date = Date()
        transaction.subAccount = mainAccount
        
        do {
            try viewContext.save()
        } catch {
            print("Error processing allowance: \(error)")
        }
    }
    
    private func deleteAllowance() {
        guard let allowance = existingAllowance else { return }
        
        viewContext.delete(allowance)
        
        do {
            try viewContext.save()
            presentationMode.wrappedValue.dismiss()
        } catch {
            print("Error deleting allowance: \(error)")
        }
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}

#Preview {
    AllowanceView(child: PersistenceController.preview.container.viewContext.registeredObjects.compactMap { $0 as? Child }.first!)
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
