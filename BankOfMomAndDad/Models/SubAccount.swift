import Foundation
import CoreData

@objc(SubAccount)
public class SubAccount: NSManagedObject {
    
}

extension SubAccount {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<SubAccount> {
        return NSFetchRequest<SubAccount>(entityName: "SubAccount")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var name: String?
    @NSManaged public var balance: Double
    @NSManaged public var isMainAccount: Bool
    @NSManaged public var dateCreated: Date?
    @NSManaged public var child: Child?
    @NSManaged public var transactions: NSSet?
    
    public var wrappedName: String {
        name ?? "Unknown Account"
    }
    
    public var formattedBalance: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        return formatter.string(from: NSNumber(value: balance)) ?? "$0.00"
    }
    
    public var transactionsArray: [Transaction] {
        let set = transactions as? Set<Transaction> ?? []
        return set.sorted { $0.wrappedDate > $1.wrappedDate }
    }
}

// MARK: Generated accessors for transactions
extension SubAccount {
    @objc(addTransactionsObject:)
    @NSManaged public func addToTransactions(_ value: Transaction)

    @objc(removeTransactionsObject:)
    @NSManaged public func removeFromTransactions(_ value: Transaction)

    @objc(addTransactions:)
    @NSManaged public func addToTransactions(_ values: NSSet)

    @objc(removeTransactions:)
    @NSManaged public func removeFromTransactions(_ values: NSSet)
}

extension SubAccount : Identifiable {

}
