import SwiftUI

struct SubAccountView: View {
    let child: Child
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.presentationMode) var presentationMode
    
    @State private var accountName = ""
    @State private var initialBalance = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Account Information")) {
                    TextField("Account Name", text: $accountName)
                        .placeholder(when: accountName.isEmpty) {
                            Text("e.g., Savings, Toy Fund, College")
                                .foregroundColor(.gray)
                        }
                    
                    TextField("Initial Balance", text: $initialBalance)
                        .keyboardType(.decimalPad)
                        .placeholder(when: initialBalance.isEmpty) {
                            Text("$0.00")
                                .foregroundColor(.gray)
                        }
                }
                
                Section(footer: Text("Sub-accounts help organize money for different purposes like savings, spending money, or specific goals.")) {
                    EmptyView()
                }
            }
            .navigationTitle("Add Sub-Account")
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
                        saveSubAccount()
                    }
                    .disabled(accountName.isEmpty)
                }
            }
        }
    }
    
    private func saveSubAccount() {
        let subAccount = SubAccount(context: viewContext)
        subAccount.id = UUID()
        subAccount.name = accountName
        subAccount.balance = Double(initialBalance) ?? 0.0
        subAccount.isMainAccount = false
        subAccount.dateCreated = Date()
        subAccount.child = child
        
        // Create initial transaction if there's a starting balance
        if let balance = Double(initialBalance), balance > 0 {
            let transaction = Transaction(context: viewContext)
            transaction.id = UUID()
            transaction.amount = balance
            transaction.type = "deposit"
            transaction.note = "Initial balance for \(accountName)"
            transaction.date = Date()
            transaction.subAccount = subAccount
        }
        
        do {
            try viewContext.save()
            presentationMode.wrappedValue.dismiss()
        } catch {
            print("Error saving sub-account: \(error)")
        }
    }
}

extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content) -> some View {

        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}

#Preview {
    SubAccountView(child: PersistenceController.preview.container.viewContext.registeredObjects.compactMap { $0 as? Child }.first!)
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
