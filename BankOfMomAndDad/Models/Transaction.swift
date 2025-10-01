import Foundation
import CoreData

@objc(Transaction)
public class Transaction: NSManagedObject {
    
}

extension Transaction {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Transaction> {
        return NSFetchRequest<Transaction>(entityName: "Transaction")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var amount: Double
    @NSManaged public var type: String? // "deposit", "withdrawal", "transfer", "allowance"
    @NSManaged public var note: String?
    @NSManaged public var date: Date?
    @NSManaged public var subAccount: SubAccount?
    
    public var wrappedType: String {
        type ?? "unknown"
    }
    
    public var wrappedNote: String {
        note ?? ""
    }
    
    public var wrappedDate: Date {
        date ?? Date()
    }
    
    public var formattedAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        let sign = amount >= 0 ? "+" : ""
        return sign + (formatter.string(from: NSNumber(value: amount)) ?? "$0.00")
    }
    
    public var typeIcon: String {
        switch wrappedType {
        case "deposit":
            return "plus.circle.fill"
        case "withdrawal":
            return "minus.circle.fill"
        case "transfer":
            return "arrow.left.arrow.right"
        case "allowance":
            return "calendar"
        default:
            return "questionmark.circle"
        }
    }
    
    public var typeColor: String {
        switch wrappedType {
        case "deposit", "allowance":
            return "green"
        case "withdrawal":
            return "red"
        case "transfer":
            return "blue"
        default:
            return "gray"
        }
    }
}

extension Transaction : Identifiable {

}
