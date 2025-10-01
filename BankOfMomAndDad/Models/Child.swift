import Foundation
import CoreData

@objc(Child)
public class Child: NSManagedObject {
    
}

extension Child {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Child> {
        return NSFetchRequest<Child>(entityName: "Child")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var name: String?
    @NSManaged public var avatarEmoji: String?
    @NSManaged public var dateCreated: Date?
    @NSManaged public var subAccounts: NSSet?
    @NSManaged public var allowances: NSSet?
    
    public var wrappedName: String {
        name ?? "Unknown Child"
    }
    
    public var wrappedAvatarEmoji: String {
        avatarEmoji ?? "👶"
    }
    
    public var totalBalance: Double {
        subAccountsArray.reduce(0) { $0 + $1.balance }
    }
    
    public var subAccountsArray: [SubAccount] {
        let set = subAccounts as? Set<SubAccount> ?? []
        return set.sorted { $0.wrappedName < $1.wrappedName }
    }
    
    public var allowancesArray: [Allowance] {
        let set = allowances as? Set<Allowance> ?? []
        return set.sorted { $0.amount > $1.amount }
    }
    
    public var mainAccount: SubAccount? {
        return subAccountsArray.first { $0.isMainAccount }
    }
}

// MARK: Generated accessors for subAccounts
extension Child {
    @objc(addSubAccountsObject:)
    @NSManaged public func addToSubAccounts(_ value: SubAccount)

    @objc(removeSubAccountsObject:)
    @NSManaged public func removeFromSubAccounts(_ value: SubAccount)

    @objc(addSubAccounts:)
    @NSManaged public func addToSubAccounts(_ values: NSSet)

    @objc(removeSubAccounts:)
    @NSManaged public func removeFromSubAccounts(_ values: NSSet)
}

// MARK: Generated accessors for allowances
extension Child {
    @objc(addAllowancesObject:)
    @NSManaged public func addToAllowances(_ value: Allowance)

    @objc(removeAllowancesObject:)
    @NSManaged public func removeFromAllowances(_ value: Allowance)

    @objc(addAllowances:)
    @NSManaged public func addToAllowances(_ values: NSSet)

    @objc(removeAllowances:)
    @NSManaged public func removeFromAllowances(_ values: NSSet)
}

extension Child : Identifiable {

}
