import Foundation
import HealthKit
import Observation

/// Thin wrapper around HealthKit for the two data types this app needs:
/// step count (read) and body mass (read + write). All reads degrade gracefully
/// to `nil` so the UI can fall back to manual entry when permission is denied.
@Observable
@MainActor
final class HealthKitManager {
    private let store = HKHealthStore()

    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }
    /// True once the user has been through the authorization sheet at least once.
    var didRequestAuthorization = false
    /// True when we successfully pulled at least one value back from Health.
    var didReceiveData = false

    private let stepType = HKQuantityType(.stepCount)
    private let weightType = HKQuantityType(.bodyMass)

    func requestAuthorization() async {
        guard isAvailable else { return }
        let read: Set<HKObjectType> = [stepType, weightType]
        let write: Set<HKSampleType> = [weightType]
        do {
            try await store.requestAuthorization(toShare: write, read: read)
        } catch {
            // A thrown error means the request itself failed; a plain denial does
            // not throw. Either way, manual entry remains available.
        }
        didRequestAuthorization = true
    }

    /// Steps accumulated since local midnight, or nil if unavailable/denied.
    func todaySteps() async -> Int? {
        let start = Calendar.current.startOfDay(for: Date())
        guard let sum = await sumQuantity(stepType, unit: .count(), start: start) else { return nil }
        didReceiveData = true
        return Int(sum)
    }

    /// Most recent body-mass sample in pounds, or nil if unavailable/denied.
    func latestWeight() async -> Double? {
        guard let sample = await mostRecentSample(weightType) else { return nil }
        didReceiveData = true
        return sample.quantity.doubleValue(for: .pound())
    }

    /// Write a manual weigh-in back to Health so other apps stay in sync.
    func writeWeight(_ pounds: Double, date: Date = Date()) async {
        let quantity = HKQuantity(unit: .pound(), doubleValue: pounds)
        let sample = HKQuantitySample(type: weightType, quantity: quantity, start: date, end: date)
        try? await store.save(sample)
    }

    // MARK: - Query helpers

    private func sumQuantity(_ type: HKQuantityType, unit: HKUnit, start: Date) async -> Double? {
        await withCheckedContinuation { continuation in
            let predicate = HKQuery.predicateForSamples(withStart: start, end: Date(), options: .strictStartDate)
            let query = HKStatisticsQuery(quantityType: type,
                                          quantitySamplePredicate: predicate,
                                          options: .cumulativeSum) { _, stats, _ in
                continuation.resume(returning: stats?.sumQuantity()?.doubleValue(for: unit))
            }
            store.execute(query)
        }
    }

    private func mostRecentSample(_ type: HKQuantityType) async -> HKQuantitySample? {
        await withCheckedContinuation { continuation in
            let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
            let query = HKSampleQuery(sampleType: type,
                                      predicate: nil,
                                      limit: 1,
                                      sortDescriptors: [sort]) { _, samples, _ in
                continuation.resume(returning: samples?.first as? HKQuantitySample)
            }
            store.execute(query)
        }
    }
}
