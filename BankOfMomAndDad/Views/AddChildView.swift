import SwiftUI

struct AddChildView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.presentationMode) var presentationMode
    
    @State private var name = ""
    @State private var selectedEmoji = "👶"
    @State private var initialBalance = ""
    @State private var allowanceAmount = ""
    @State private var allowanceDay = 0 // Sunday = 0
    @State private var enableAllowance = true
    
    private let emojiOptions = ["👶", "👧", "🧒", "👦", "👧🏻", "👦🏻", "👧🏽", "👦🏽", "👧🏿", "👦🏿", "🎨", "⚽️", "🎮", "📚", "🎵", "🌟"]
    private let dayOptions = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Child Information")) {
                    TextField("Child's Name", text: $name)
                    
                    VStack(alignment: .leading) {
                        Text("Avatar")
                            .font(.headline)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 8), spacing: 10) {
                            ForEach(emojiOptions, id: \.self) { emoji in
                                Button(action: { selectedEmoji = emoji }) {
                                    Text(emoji)
                                        .font(.system(size: 24))
                                        .frame(width: 40, height: 40)
                                        .background(selectedEmoji == emoji ? Color.blue.opacity(0.3) : Color.clear)
                                        .cornerRadius(8)
                                }
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                Section(header: Text("Starting Balance")) {
                    TextField("$0.00", text: $initialBalance)
                        .keyboardType(.decimalPad)
                }
                
                Section(header: Text("Weekly Allowance")) {
                    Toggle("Enable Weekly Allowance", isOn: $enableAllowance)
                    
                    if enableAllowance {
                        TextField("$0.00", text: $allowanceAmount)
                            .keyboardType(.decimalPad)
                        
                        Picker("Day of Week", selection: $allowanceDay) {
                            ForEach(0..<dayOptions.count, id: \.self) { index in
                                Text(dayOptions[index]).tag(index)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                    }
                }
            }
            .navigationTitle("Add Child")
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
                        saveChild()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
    
    private func saveChild() {
        let child = Child(context: viewContext)
        child.id = UUID()
        child.name = name
        child.avatarEmoji = selectedEmoji
        child.dateCreated = Date()
        
        // Create main account
        let mainAccount = SubAccount(context: viewContext)
        mainAccount.id = UUID()
        mainAccount.name = "Main Account"
        mainAccount.balance = Double(initialBalance) ?? 0.0
        mainAccount.isMainAccount = true
        mainAccount.dateCreated = Date()
        mainAccount.child = child
        
        // Create initial transaction if there's a starting balance
        if let balance = Double(initialBalance), balance > 0 {
            let transaction = Transaction(context: viewContext)
            transaction.id = UUID()
            transaction.amount = balance
            transaction.type = "deposit"
            transaction.note = "Initial balance"
            transaction.date = Date()
            transaction.subAccount = mainAccount
        }
        
        // Create allowance if enabled
        if enableAllowance, let amount = Double(allowanceAmount), amount > 0 {
            let allowance = Allowance(context: viewContext)
            allowance.id = UUID()
            allowance.amount = amount
            allowance.isActive = true
            allowance.dayOfWeek = Int16(allowanceDay)
            allowance.child = child
        }
        
        do {
            try viewContext.save()
            presentationMode.wrappedValue.dismiss()
        } catch {
            print("Error saving child: \(error)")
        }
    }
}

#Preview {
    AddChildView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
