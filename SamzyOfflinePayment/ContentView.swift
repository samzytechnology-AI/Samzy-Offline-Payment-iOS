import SwiftUI
import SwiftData
import UIKit

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PaymentRecord.createdAt, order: .reverse) private var records: [PaymentRecord]
    @State private var tab = 0

    var body: some View {
        TabView(selection: $tab) {
            PaymentHomeView()
                .tabItem { Label("Payments", systemImage: "arrow.left.arrow.right") }
                .tag(0)
            HistoryView()
                .tabItem { Label("History", systemImage: "clock.arrow.circlepath") }
                .tag(1)
        }
        .tint(Color(red: 0.12, green: 0.31, blue: 0.84))
    }
}

struct PaymentHomeView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var search = ""
    @State private var selected: BankProvider?
    @State private var showForm = false

    private var filtered: [BankProvider] {
        search.isEmpty ? BankProvider.all : BankProvider.all.filter { $0.name.localizedCaseInsensitiveContains(search) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("SAMZY").font(.caption.bold()).tracking(2).foregroundStyle(.white.opacity(0.75))
                        Text("Payments, made clearer.").font(.system(size: 27, weight: .bold)).foregroundStyle(.white)
                        Text("Prepare a payment and continue securely with your bank.").font(.subheadline).foregroundStyle(.white.opacity(0.82))
                    }
                    .padding(22).frame(maxWidth: .infinity, alignment: .leading)
                    .background(LinearGradient(colors: [Color(red: 0.04, green: 0.10, blue: 0.28), Color(red: 0.12, green: 0.31, blue: 0.84)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 24))

                    Text("Choose a bank or provider").font(.title3.bold())
                    TextField("Search banks", text: $search)
                        .textFieldStyle(.roundedBorder)
                        .autocorrectionDisabled()
                    LazyVStack(spacing: 10) {
                        ForEach(filtered) { bank in
                            Button {
                                selected = bank
                                showForm = true
                            } label: {
                                HStack(spacing: 14) {
                                    Image(systemName: "building.columns.fill")
                                        .font(.title3).foregroundStyle(.blue)
                                        .frame(width: 46, height: 46)
                                        .background(Color.blue.opacity(0.09), in: RoundedRectangle(cornerRadius: 13))
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(bank.name).font(.headline).foregroundStyle(.primary)
                                        Text(bank.subtitle).font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(.secondary)
                                }
                                .padding(13).background(.background, in: RoundedRectangle(cornerRadius: 16))
                                .overlay(RoundedRectangle(cornerRadius: 16).stroke(.gray.opacity(0.15)))
                            }.buttonStyle(.plain)
                        }
                    }
                    Text("Samzy does not initiate or verify bank transfers. Complete and verify every payment inside your bank's official channel.")
                        .font(.footnote).foregroundStyle(.secondary).padding(.top, 4)
                }.padding()
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("Samzy Offline Payment")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showForm) {
                if let selected { PreparePaymentView(provider: selected) }
            }
        }
    }
}

struct PreparePaymentView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    let provider: BankProvider
    @State private var recipient = ""
    @State private var account = ""
    @State private var amount = ""
    @State private var reference = ""
    @State private var saved = false

    private var parsedAmount: Decimal? { Decimal(string: amount.replacingOccurrences(of: ",", with: "")) }
    private var valid: Bool { !recipient.trimmingCharacters(in: .whitespaces).isEmpty && account.count >= 5 && (parsedAmount ?? 0) > 0 }

    var body: some View {
        NavigationStack {
            Form {
                Section("Selected provider") {
                    Label(provider.name, systemImage: "building.columns.fill")
                    Text("This prepares payment details only. You will complete the transfer in your provider's official app or channel.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                Section("Recipient details") {
                    TextField("Recipient full name", text: $recipient)
                    TextField("Account number", text: $account).keyboardType(.numberPad)
                    TextField("Amount (NGN)", text: $amount).keyboardType(.decimalPad)
                    TextField("Payment reference (optional)", text: $reference)
                }
                Section {
                    Button("Save payment preparation") { saveRecord() }
                        .disabled(!valid || saved)
                }
            }
            .navigationTitle("Prepare payment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Close") { dismiss() } } }
            .alert("Saved to history", isPresented: $saved) {
                Button("Continue", role: .cancel) { dismiss() }
            } message: {
                Text("Your payment details are saved as Prepared. No money has been sent and no payment success is claimed.")
            }
        }
    }

    private func saveRecord() {
        guard let parsedAmount else { return }
        let record = PaymentRecord(provider: provider, recipientName: recipient, accountNumber: account, amount: parsedAmount, reference: reference)
        modelContext.insert(record)
        try? modelContext.save()
        saved = true
    }
}

struct HistoryView: View {
    @Query(sort: \PaymentRecord.createdAt, order: .reverse) private var records: [PaymentRecord]
    @State private var selected: PaymentRecord?
    var body: some View {
        NavigationStack {
            Group {
                if records.isEmpty {
                    ContentUnavailableView("No payments yet", systemImage: "clock", description: Text("Prepared payments will appear here."))
                } else {
                    List(records) { record in
                        Button { selected = record } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(record.recipientName).font(.headline).foregroundStyle(.primary)
                                    Text("\(record.providerName) • \(record.accountNumber)").font(.caption).foregroundStyle(.secondary)
                                    Text(record.createdAt, format: .dateTime.month().day().hour().minute()).font(.caption2).foregroundStyle(.secondary)
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 5) {
                                    Text(record.amount, format: .currency(code: "NGN")).font(.subheadline.bold()).foregroundStyle(.primary)
                                    Text(record.status.rawValue).font(.caption2.bold()).foregroundStyle(record.status == .confirmed ? .green : .orange)
                                }
                            }.padding(.vertical, 4)
                        }
                    }
                }
            }
            .navigationTitle("Transaction history")
            .sheet(item: $selected) { ReceiptView(record: $0) }
        }
    }
}

struct ReceiptView: View {
    let record: PaymentRecord
    @State private var shareItem: SharePayload?
    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                Image(systemName: record.status == .confirmed ? "checkmark.seal.fill" : "doc.text.image")
                    .font(.system(size: 48)).foregroundStyle(record.status == .confirmed ? .green : .blue)
                Text(record.status == .confirmed ? "Payment confirmed" : "Payment record")
                    .font(.title2.bold())
                Text(record.status.rawValue.uppercased()).font(.caption.bold()).tracking(1).foregroundStyle(.secondary)
                VStack(alignment: .leading, spacing: 13) {
                    receiptRow("Recipient", record.recipientName)
                    receiptRow("Account", record.accountNumber)
                    receiptRow("Provider", record.providerName)
                    receiptRow("Amount", record.amount.formatted(.currency(code: "NGN")))
                    receiptRow("Reference", record.reference.isEmpty ? "Not provided" : record.reference)
                    receiptRow("Date", record.createdAt.formatted(date: .long, time: .shortened))
                }
                .padding(18).frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
                Text(record.status == .confirmed ? "Confirmation was recorded by an authorised verification source." : "NOT PROOF OF PAYMENT • This record does not confirm that funds were transferred.")
                    .font(.caption).multilineTextAlignment(.center).foregroundStyle(.secondary)
                Button { makeShareImage() } label: {
                    Label("Share PNG receipt", systemImage: "square.and.arrow.up")
                        .font(.headline).frame(maxWidth: .infinity).padding()
                        .background(Color.blue, in: RoundedRectangle(cornerRadius: 14)).foregroundStyle(.white)
                }
                Spacer()
            }.padding()
            .navigationTitle("Receipt").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { shareItem = nil } } }
            .sheet(item: $shareItem) { payload in ShareSheet(items: [payload.url]) }
        }
    }

    private func receiptRow(_ title: String, _ value: String) -> some View {
        HStack(alignment: .top) {
            Text(title).foregroundStyle(.secondary)
            Spacer(minLength: 12)
            Text(value).multilineTextAlignment(.trailing).fontWeight(.medium)
        }.font(.subheadline)
    }

    private func makeShareImage() {
        let renderer = ImageRenderer(content: receiptArtwork.frame(width: 360).padding(20).background(.white))
        renderer.scale = 3
        guard let image = renderer.uiImage,
              let data = image.pngData() else { return }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Samzy-Receipt-\(record.id.uuidString).png")
        do {
            try data.write(to: url, options: .atomic)
            shareItem = SharePayload(url: url)
        } catch { shareItem = nil }
    }

    private var receiptArtwork: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("SAMZY TECHNOLOGY").font(.caption.bold()).tracking(2).foregroundStyle(.blue)
            Text("Payment record").font(.largeTitle.bold()).foregroundStyle(.black)
            Text(record.status.rawValue.uppercased()).font(.caption.bold()).foregroundStyle(.orange)
            Divider()
            receiptRow("Recipient", record.recipientName)
            receiptRow("Account", record.accountNumber)
            receiptRow("Provider", record.providerName)
            receiptRow("Amount", record.amount.formatted(.currency(code: "NGN")))
            receiptRow("Reference", record.reference.isEmpty ? "Not provided" : record.reference)
            receiptRow("Date", record.createdAt.formatted(date: .long, time: .shortened))
            Divider()
            Text(record.status == .confirmed ? "CONFIRMED — independently verified" : "NOT PROOF OF PAYMENT — funds transfer not confirmed")
                .font(.footnote.bold()).foregroundStyle(.black)
            Text("Generated by Samzy Offline Payment").font(.caption2).foregroundStyle(.gray)
        }.padding(22).background(.white)
    }
}

struct SharePayload: Identifiable {
    let id = UUID()
    let url: URL
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
