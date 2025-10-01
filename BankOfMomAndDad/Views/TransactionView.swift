import SwiftUI

struct TransactionView: View {
    let child: Child
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.presentationMode) var presentationMode
    
    @State private var selectedAccount: SubAccount?
    @State private var transactionType = "deposit"
    @State private var amount = ""
    @State private var note = ""
    @State private var selectedDate = Date()
    
    private let transactionTypes = [
        ("deposit", "Deposit", "plus.circle.fill", Color.green),
        ("withdrawal", "Withdrawal", "minus.circle.fill", Color.red),
        ("transfer", "Transfer", "arrow.left.arrow.right", Color.blue)
    ]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Transaction Details")) {
                    Picker("Account", selection: $selectedAccount) {
                        ForEach(child.subAccountsArray) { account in
                            Text(account.wrappedName).tag(account as SubAccount?)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                    
                    Picker("Type", selection: $transactionType) {
                        ForEach(transactionTypes, id: \.0) { type in
                            HStack {
                                Image(systemName: type.2)
                                    .foregroundColor(type.3)
                                Text(type.1)
                            }
                            .tag(type.0)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    
                    TextField("Amount", text: $amount)
                        .keyboardType(.decimalPad)
                        .placeholder(when: amount.isEmpty) {
                            Text("$0.00")
                                .foregroundColor(.gray)
                        }
                    
                    TextField("Note", text: $note)
                        .placeholder(when: note.isEmpty) {
                            Text("Optional description")
                                .foregroundColor(.gray)
                        }
                    
                    DatePicker("Date", selection: $selectedDate, displayedComponents: [.date, .hourAndMinute])
                }
                
                if transactionType == "transfer" {
                    TransferSection(child: child, selectedAccount: $selectedAccount)
                }
                
                Section(footer: transactionFooterText) {
                    EmptyView()
                }
            }
            .navigationTitle("Add Transaction")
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
                        saveTransaction()
                    }
                    .disabled(!canSaveTransaction)
                }
            }
        }
        .onAppear {
            selectedAccount = child.mainAccount
        }
    }
    
    private var transactionFooterText: Text {
        switch transactionType {
        case "deposit":
            return Text("Add money to the selected account.")
        case "withdrawal":
            return Text("Remove money from the selected account.")
        case "transfer":
            return Text("Move money between accounts.")
        default:
            return Text("")
        }
    }
    
    private var canSaveTransaction: Bool {
        guard let _ = selectedAccount,
              let amountValue = Double(amount),
              amountValue > 0 else {
            return false
        }
        
        if transactionType == "withdrawal" {
            return selectedAccount!.balance >= amountValue
        }
        
        return true
    }
    
    private func saveTransaction() {
        guard let account = selectedAccount,
              let amountValue = Double(amount) else {
            return
        }
        
        let transaction = Transaction(context: viewContext)
        transaction.id = UUID()
        transaction.amount = transactionType == "withdrawal" ? -amountValue : amountValue
        transaction.type = transactionType
        transaction.note = note.isEmpty ? "\(transactionType.capitalized)" : note
        transaction.date = selectedDate
        transaction.subAccount = account
        
        // Update account balance
        switch transactionType {
        case "deposit":
            account.balance += amountValue
        case "withdrawal":
            account.balance -= amountValue
        case "transfer":
            // Transfer logic would be more complex in a real app
            // For now, we'll treat it as a withdrawal from the selected account
            account.balance -= amountValue
        default:
            break
        }
        
        do {
            try viewContext.save()
            presentationMode.wrappedValue.dismiss()
        } catch {
            print("Error saving transaction: \(error)")
        }
    }
}

struct TransferSection: View {
    let child: Child
    @Binding var selectedAccount: SubAccount?
    @State private var destinationAccount: SubAccount?
    
    var body: some View {
        Section(header: Text("Transfer To")) {
            Picker("Destination Account", selection: $destinationAccount) {
                ForEach(child.subAccountsArray.filter { $0 != selectedAccount }) { account in
                    Text(account.wrappedName).tag(account as SubAccount?)
                }
            }
            .pickerStyle(MenuPickerStyle())
        }
    }
}

#Preview {
    TransactionView(child: PersistenceController.preview.container.viewContext.registeredObjects.compactMap { $0 as? Child }.first!)
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
