import Foundation
import CoreData

@objc(Allowance)
public class Allowance: NSManagedObject {
    
}

extension Allowance {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Allowance> {
        return NSFetchRequest<Allowance>(entityName: "Allowance")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var amount: Double
    @NSManaged public var isActive: Bool
    @NSManaged public var dayOfWeek: Int16 // 0 = Sunday, 1 = Monday, etc.
    @NSManaged public var lastProcessed: Date?
    @NSManaged public var child: Child?
    
    public var formattedAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        return formatter.string(from: NSNumber(value: amount)) ?? "$0.00"
    }
    
    public var dayOfWeekString: String {
        let days = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
        return days[Int(dayOfWeek)]
    }
    
    public var isReadyForProcessing: Bool {
        guard isActive else { return false }
        
        let calendar = Calendar.current
        let now = Date()
        let currentDayOfWeek = calendar.component(.weekday, from: now) - 1
        
        // Check if today is the allowance day
        guard currentDayOfWeek == dayOfWeek else { return false }
        
        // Check if we've already processed this week
        if let lastProcessed = lastProcessed {
            let daysSinceLastProcessed = calendar.dateComponents([.day], from: lastProcessed, to: now).day ?? 0
            return daysSinceLastProcessed >= 7
        }
        
        return true
    }
}

extension Allowance : Identifiable {

}
