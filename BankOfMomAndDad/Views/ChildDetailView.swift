import SwiftUI

struct ChildDetailView: View {
    let child: Child
    @Environment(\.managedObjectContext) private var viewContext
    @State private var showingAddSubAccount = false
    @State private var showingTransactionView = false
    @State private var showingAllowanceView = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header with child info
                headerView
                
                // Total balance card
                totalBalanceCard
                
                // Sub-accounts section
                subAccountsSection
                
                // Recent transactions
                recentTransactionsSection
                
                // Allowance section
                allowanceSection
                
                Spacer(minLength: 100)
            }
            .padding()
        }
        .navigationTitle(child.wrappedName)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: { showingAddSubAccount = true }) {
                        Label("Add Sub-Account", systemImage: "plus.circle")
                    }
                    
                    Button(action: { showingTransactionView = true }) {
                        Label("Add Transaction", systemImage: "plus.square")
                    }
                    
                    Button(action: { showingAllowanceView = true }) {
                        Label("Manage Allowance", systemImage: "calendar")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingAddSubAccount) {
            SubAccountView(child: child)
        }
        .sheet(isPresented: $showingTransactionView) {
            TransactionView(child: child)
        }
        .sheet(isPresented: $showingAllowanceView) {
            AllowanceView(child: child)
        }
    }
    
    private var headerView: some View {
        HStack {
            Text(child.wrappedAvatarEmoji)
                .font(.system(size: 60))
                .frame(width: 80, height: 80)
                .background(Color.gray.opacity(0.1))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 8) {
                Text(child.wrappedName)
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Member since \(formattedDate(child.dateCreated))")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
    }
    
    private var totalBalanceCard: some View {
        VStack(spacing: 12) {
            Text("Total Balance")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text(formatCurrency(child.totalBalance))
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(child.totalBalance >= 0 ? .primary : .red)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
    
    private var subAccountsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Accounts")
                    .font(.headline)
                
                Spacer()
                
                Button(action: { showingAddSubAccount = true }) {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.blue)
                }
            }
            
            ForEach(child.subAccountsArray) { account in
                SubAccountRowView(account: account)
            }
        }
    }
    
    private var recentTransactionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Transactions")
                    .font(.headline)
                
                Spacer()
                
                Button(action: { showingTransactionView = true }) {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.blue)
                }
            }
            
            let allTransactions = child.subAccountsArray.flatMap { $0.transactionsArray }.sorted { $0.wrappedDate > $1.wrappedDate }
            
            if allTransactions.isEmpty {
                Text("No transactions yet")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
            } else {
                ForEach(Array(allTransactions.prefix(5))) { transaction in
                    TransactionRowView(transaction: transaction)
                }
            }
        }
    }
    
    private var allowanceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Allowance")
                    .font(.headline)
                
                Spacer()
                
                Button(action: { showingAllowanceView = true }) {
                    Image(systemName: "calendar")
                        .foregroundColor(.blue)
                }
            }
            
            if let allowance = child.allowancesArray.first(where: { $0.isActive }) {
                AllowanceRowView(allowance: allowance)
            } else {
                Text("No active allowance")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
            }
        }
    }
    
    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        return formatter.string(from: NSNumber(value: amount)) ?? "$0.00"
    }
    
    private func formattedDate(_ date: Date?) -> String {
        guard let date = date else { return "Unknown" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}

struct SubAccountRowView: View {
    let account: SubAccount
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(account.wrappedName)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    if account.isMainAccount {
                        Text("MAIN")
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(4)
                    }
                }
                
                Text("\(account.transactionsArray.count) transactions")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text(account.formattedBalance)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(account.balance >= 0 ? .primary : .red)
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(8)
    }
}

struct TransactionRowView: View {
    let transaction: Transaction
    
    var body: some View {
        HStack {
            Image(systemName: transaction.typeIcon)
                .foregroundColor(colorForType(transaction.typeColor))
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.wrappedNote)
                    .font(.subheadline)
                
                Text(formattedDate(transaction.wrappedDate))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text(transaction.formattedAmount)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(transaction.amount >= 0 ? .green : .red)
        }
        .padding(.vertical, 8)
    }
    
    private func colorForType(_ colorString: String) -> Color {
        switch colorString {
        case "green": return .green
        case "red": return .red
        case "blue": return .blue
        default: return .gray
        }
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

struct AllowanceRowView: View {
    let allowance: Allowance
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("\(allowance.formattedAmount) every \(allowance.dayOfWeekString)")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                if let lastProcessed = allowance.lastProcessed {
                    Text("Last processed: \(formattedDate(lastProcessed))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else {
                    Text("Never processed")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            if allowance.isReadyForProcessing {
                Text("Ready")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(4)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(8)
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: date)
    }
}

#Preview {
    NavigationView {
        ChildDetailView(child: PersistenceController.preview.container.viewContext.registeredObjects.compactMap { $0 as? Child }.first!)
    }
    .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
