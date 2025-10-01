import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    static var preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext
        
        // Create sample data for previews
        let sampleChild = Child(context: viewContext)
        sampleChild.id = UUID()
        sampleChild.name = "Emma"
        sampleChild.avatarEmoji = "👧"
        sampleChild.dateCreated = Date()
        
        let mainAccount = SubAccount(context: viewContext)
        mainAccount.id = UUID()
        mainAccount.name = "Main Account"
        mainAccount.balance = 25.50
        mainAccount.isMainAccount = true
        mainAccount.dateCreated = Date()
        mainAccount.child = sampleChild
        
        let savingsAccount = SubAccount(context: viewContext)
        savingsAccount.id = UUID()
        savingsAccount.name = "Savings"
        savingsAccount.balance = 15.75
        savingsAccount.isMainAccount = false
        savingsAccount.dateCreated = Date()
        savingsAccount.child = sampleChild
        
        let allowance = Allowance(context: viewContext)
        allowance.id = UUID()
        allowance.amount = 5.00
        allowance.isActive = true
        allowance.dayOfWeek = 0 // Sunday
        allowance.lastProcessed = Date().addingTimeInterval(-7 * 24 * 60 * 60) // Week ago
        allowance.child = sampleChild
        
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        return result
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "BankOfMomAndDad")
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
    
    func save() {
        let context = container.viewContext

        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nsError = error as NSError
                fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
            }
        }
    }
    
    func processAllowances() {
        let context = container.viewContext
        let request: NSFetchRequest<Allowance> = Allowance.fetchRequest()
        request.predicate = NSPredicate(format: "isActive == true")
        
        do {
            let allowances = try context.fetch(request)
            for allowance in allowances {
                processAllowanceIfNeeded(allowance: allowance, context: context)
            }
            save()
        } catch {
            print("Error processing allowances: \(error)")
        }
    }
    
    private func processAllowanceIfNeeded(allowance: Allowance, context: NSManagedObjectContext) {
        let calendar = Calendar.current
        let now = Date()
        
        // Get the current day of week (0 = Sunday, 1 = Monday, etc.)
        let currentDayOfWeek = calendar.component(.weekday, from: now) - 1
        
        // Check if today is the allowance day
        guard currentDayOfWeek == allowance.dayOfWeek else { return }
        
        // Check if we've already processed this week
        if let lastProcessed = allowance.lastProcessed {
            let daysSinceLastProcessed = calendar.dateComponents([.day], from: lastProcessed, to: now).day ?? 0
            if daysSinceLastProcessed < 7 { return }
        }
        
        // Find the main account for this child
        guard let child = allowance.child,
              let mainAccount = child.subAccountsArray.first(where: { $0.isMainAccount }) else { return }
        
        // Add the allowance to the main account
        mainAccount.balance += allowance.amount
        allowance.lastProcessed = now
        
        // Create a transaction record
        let transaction = Transaction(context: context)
        transaction.id = UUID()
        transaction.amount = allowance.amount
        transaction.type = "allowance"
        transaction.note = "Weekly allowance"
        transaction.date = now
        transaction.subAccount = mainAccount
    }
}
