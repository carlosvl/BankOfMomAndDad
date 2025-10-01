import SwiftUI
import CoreData

struct ChildrenListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Child.name, ascending: true)],
        animation: .default)
    private var children: FetchedResults<Child>
    
    @State private var showingAddChild = false
    
    var body: some View {
        NavigationView {
            VStack {
                if children.isEmpty {
                    emptyStateView
                } else {
                    List {
                        ForEach(children) { child in
                            NavigationLink(destination: ChildDetailView(child: child)) {
                                ChildRowView(child: child)
                            }
                        }
                        .onDelete(perform: deleteChildren)
                    }
                }
            }
            .navigationTitle("Bank of Mom & Dad")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddChild = true }) {
                        Image(systemName: "plus")
                    }
                }
                
                if !children.isEmpty {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Process Allowances") {
                            PersistenceController.shared.processAllowances()
                        }
                    }
                }
            }
            .sheet(isPresented: $showingAddChild) {
                AddChildView()
            }
        }
        .onAppear {
            // Process allowances when app loads
            PersistenceController.shared.processAllowances()
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "person.3.fill")
                .font(.system(size: 64))
                .foregroundColor(.secondary)
            
            Text("No Children Added")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Add your first child to start tracking their money")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button(action: { showingAddChild = true }) {
                Label("Add Child", systemImage: "plus")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(10)
            }
        }
        .padding()
    }
    
    private func deleteChildren(offsets: IndexSet) {
        withAnimation {
            offsets.map { children[$0] }.forEach(viewContext.delete)
            
            do {
                try viewContext.save()
            } catch {
                print("Error deleting child: \(error)")
            }
        }
    }
}

struct ChildRowView: View {
    let child: Child
    
    var body: some View {
        HStack {
            Text(child.wrappedAvatarEmoji)
                .font(.system(size: 32))
                .frame(width: 50, height: 50)
                .background(Color.gray.opacity(0.1))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(child.wrappedName)
                    .font(.headline)
                
                Text("\(child.subAccountsArray.count) accounts")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(formatCurrency(child.totalBalance))
                    .font(.headline)
                    .foregroundColor(child.totalBalance >= 0 ? .primary : .red)
                
                if let allowance = child.allowancesArray.first(where: { $0.isActive }) {
                    Text("\(allowance.formattedAmount) weekly")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
    
    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        return formatter.string(from: NSNumber(value: amount)) ?? "$0.00"
    }
}

#Preview {
    ChildrenListView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
