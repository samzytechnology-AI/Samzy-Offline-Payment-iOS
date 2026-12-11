import Foundation
import SwiftData

enum PaymentStatus: String, Codable, CaseIterable {
    case prepared = "Prepared"
    case handedOff = "Handed off"
    case pending = "Pending"
    case failed = "Failed"
    case confirmed = "Confirmed"
}

struct BankProvider: Identifiable, Hashable {
    let id: String
    let name: String
    let subtitle: String
    static let all: [BankProvider] = [
        .init(id: "opay", name: "OPay", subtitle: "Digital wallet"),
        .init(id: "moniepoint", name: "Moniepoint", subtitle: "Business and personal banking"),
        .init(id: "kuda", name: "Kuda", subtitle: "Digital bank"),
        .init(id: "firstbank", name: "FirstBank", subtitle: "Commercial bank"),
        .init(id: "palmpay", name: "PalmPay", subtitle: "Digital wallet"),
        .init(id: "access", name: "Access Bank", subtitle: "Commercial bank"),
        .init(id: "gtbank", name: "GTBank", subtitle: "Commercial bank"),
        .init(id: "zenith", name: "Zenith Bank", subtitle: "Commercial bank"),
        .init(id: "uba", name: "UBA", subtitle: "Commercial bank"),
        .init(id: "union", name: "Union Bank", subtitle: "Commercial bank")
    ]
}

@Model
final class PaymentRecord {
    var id: UUID
    var providerID: String
    var providerName: String
    var recipientName: String
    var accountNumber: String
    var amount: Decimal
    var reference: String
    var statusRaw: String
    var createdAt: Date
    var note: String

    var status: PaymentStatus {
        get { PaymentStatus(rawValue: statusRaw) ?? .prepared }
        set { statusRaw = newValue.rawValue }
    }

    init(provider: BankProvider, recipientName: String, accountNumber: String, amount: Decimal, reference: String) {
        self.id = UUID()
        self.providerID = provider.id
        self.providerName = provider.name
        self.recipientName = recipientName
        self.accountNumber = accountNumber
        self.amount = amount
        self.reference = reference
        self.statusRaw = PaymentStatus.prepared.rawValue
        self.createdAt = .now
        self.note = "Not independently verified"
    }
}
