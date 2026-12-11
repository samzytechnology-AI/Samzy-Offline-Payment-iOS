import XCTest
@testable import SamzyOfflinePayment

final class PaymentModelTests: XCTestCase {
    func testProviderDirectoryHasUniqueIDs() {
        let ids = BankProvider.all.map(\.id)
        XCTAssertEqual(ids.count, Set(ids).count)
        XCTAssertTrue(BankProvider.all.contains { $0.name == "OPay" })
        XCTAssertTrue(BankProvider.all.contains { $0.name == "Moniepoint" })
    }

    func testNewPaymentIsNeverMarkedConfirmed() {
        let provider = BankProvider.all[0]
        let record = PaymentRecord(provider: provider, recipientName: "Test Recipient", accountNumber: "0123456789", amount: 1500, reference: "TEST-001")
        XCTAssertEqual(record.status, .prepared)
        XCTAssertNotEqual(record.status, .confirmed)
    }
}
