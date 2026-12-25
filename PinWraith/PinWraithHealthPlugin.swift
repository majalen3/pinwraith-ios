import Foundation
import HealthKit

/// Two-way Apple HealthKit plugin exposed to the live PinWraith PWA as
/// `window.Capacitor.Plugins.PinWraithHealth`.
///
/// Apple privacy & review rules enforced here:
/// - Strictly opt-in; never prompts on app launch.
/// - Per-type optional READ permissions: activeCalories, heartRate, steps, workouts.
/// - Denied or empty reads return null fields cleanly (never an error or re-prompt loop).
/// - WRITE saves a finished bowling series as an HKWorkout (.bowling) with duration and
///   active energy burned, skipping if an overlapping Bowling workout already exists
///   (e.g., recorded by Apple Watch) so Activity rings are never double-counted.
final class PinWraithHealthPlugin {
    static let shared = PinWraithHealthPlugin()
    private let store = HKHealthStore()

    private static func parseISO(_ value: String) -> Date? {
        let withFrac = ISO8601DateFormatter()
        withFrac.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let d = withFrac.date(from: value) { return d }
        let plain = ISO8601DateFormatter()
        plain.formatOptions = [.withInternetDateTime]
        return plain.date(from: value)
    }

    func handle(method: String, args: [String: Any], completion: @escaping ([String: Any]) -> Void) {
        switch method {
        case "isAvailable":
            completion(["available": HKHealthStore.isHealthDataAvailable()])

        case "requestPermissions":
            let readKeys = (args["read"] as? [String]) ?? []
            let wantWrite = (args["write"] as? Bool) ?? false
            requestPermissions(readKeys: readKeys, write: wantWrite, completion: completion)

        case "readSessionWindow":
            let startStr = (args["startIso"] as? String) ?? ""
            let endStr = (args["endIso"] as? String) ?? ""
            guard let start = Self.parseISO(startStr), let end = Self.parseISO(endStr), end > start else {
                completion(Self.emptyWindow())
                return
            }
            readSessionWindow(start: start, end: end, completion: completion)

        case "writeBowlingWorkout":
            let startStr = (args["startIso"] as? String) ?? ""
            let endStr = (args["endIso"] as? String) ?? ""
            let calories = (args["calories"] as? Double) ?? Double((args["calories"] as? Int) ?? 0)
            let caloriesSource = (args["caloriesSource"] as? String) ?? "estimate"
            guard let start = Self.parseISO(startStr), let end = Self.parseISO(endStr), end > start else {
                completion(["written": false, "reason": "invalid_window"])
                return
            }
            writeBowlingWorkout(start: start, end: end, calories: calories, caloriesSource: caloriesSource, completion: completion)

        default:
            completion(["ok": false, "error": "unknown_method"])
        }
    }

    private static func emptyWindow() -> [String: Any] {
        return [
            "calories": NSNull(),
            "heartRateAvg": NSNull(),
            "heartRatePeak": NSNull(),
            "steps": NSNull(),
            "hasExistingWorkout": false
        ]
    }

    private func requestPermissions(readKeys: [String], write: Bool, completion: @escaping ([String: Any]) -> Void) {
        guard HKHealthStore.isHealthDataAvailable() else {
            completion(["ok": false, "available": false])
            return
        }
        var readTypes = Set<HKObjectType>()
        for key in readKeys {
            switch key {
            case "activeCalories":
                if let t = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned) { readTypes.insert(t) }
            case "heartRate":
                if let t = HKObjectType.quantityType(forIdentifier: .heartRate) { readTypes.insert(t) }
            case "steps":
                if let t = HKObjectType.quantityType(forIdentifier: .stepCount) { readTypes.insert(t) }
            case "workouts":
                readTypes.insert(HKObjectType.workoutType())
            default:
                break
            }
        }
        var writeTypes = Set<HKSampleType>()
        if write {
            writeTypes.insert(HKObjectType.workoutType())
            if let cal = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned) {
                writeTypes.insert(cal)
            }
        }
        if readTypes.isEmpty && writeTypes.isEmpty {
            completion(["ok": true, "available": true])
            return
        }
        store.requestAuthorization(toShare: writeTypes, read: readTypes) { success, _ in
            DispatchQueue.main.async {
                completion(["ok": success, "available": true])
            }
        }
    }

    private func readSessionWindow(start: Date, end: Date, completion: @escaping ([String: Any]) -> Void) {
        guard HKHealthStore.isHealthDataAvailable() else {
            completion(Self.emptyWindow())
            return
        }
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)
        let group = DispatchGroup()
        let lock = NSLock()

        var caloriesVal: Double?
        var hrAvgVal: Double?
        var hrPeakVal: Double?
        var stepsVal: Double?
        var hasExisting = false

        if let calType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) {
            group.enter()
            let q = HKStatisticsQuery(quantityType: calType, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, stats, _ in
                if let v = stats?.sumQuantity()?.doubleValue(for: .kilocalorie()), v > 0 {
                    lock.lock(); caloriesVal = v; lock.unlock()
                }
                group.leave()
            }
            store.execute(q)
        }

        if let hrType = HKQuantityType.quantityType(forIdentifier: .heartRate) {
            group.enter()
            let unit = HKUnit.count().unitDivided(by: .minute())
            let q = HKStatisticsQuery(quantityType: hrType, quantitySamplePredicate: predicate, options: [.discreteAverage, .discreteMax]) { _, stats, _ in
                let avg = stats?.averageQuantity()?.doubleValue(for: unit)
                let peak = stats?.maximumQuantity()?.doubleValue(for: unit)
                lock.lock()
                if let a = avg, a > 0 { hrAvgVal = a }
                if let p = peak, p > 0 { hrPeakVal = p }
                lock.unlock()
                group.leave()
            }
            store.execute(q)
        }

        if let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount) {
            group.enter()
            let q = HKStatisticsQuery(quantityType: stepType, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, stats, _ in
                if let v = stats?.sumQuantity()?.doubleValue(for: .count()), v > 0 {
                    lock.lock(); stepsVal = v; lock.unlock()
                }
                group.leave()
            }
            store.execute(q)
        }

        group.enter()
        let workoutPred = NSCompoundPredicate(andPredicateWithSubpredicates: [
            HKQuery.predicateForWorkouts(with: .bowling),
            HKQuery.predicateForSamples(withStart: start.addingTimeInterval(-300), end: end.addingTimeInterval(300), options: [])
        ])
        let wq = HKSampleQuery(sampleType: .workoutType(), predicate: workoutPred, limit: 1, sortDescriptors: nil) { _, samples, _ in
            if let list = samples, !list.isEmpty {
                lock.lock(); hasExisting = true; lock.unlock()
            }
            group.leave()
        }
        store.execute(wq)

        group.notify(queue: .main) {
            completion([
                "calories": caloriesVal as Any? ?? NSNull(),
                "heartRateAvg": hrAvgVal as Any? ?? NSNull(),
                "heartRatePeak": hrPeakVal as Any? ?? NSNull(),
                "steps": stepsVal as Any? ?? NSNull(),
                "hasExistingWorkout": hasExisting
            ])
        }
    }

    private func writeBowlingWorkout(start: Date, end: Date, calories: Double, caloriesSource: String, completion: @escaping ([String: Any]) -> Void) {
        guard HKHealthStore.isHealthDataAvailable() else {
            completion(["written": false, "reason": "unavailable"])
            return
        }
        // Check for an existing overlapping Bowling workout first so Watch rings are never double-counted.
        let workoutPred = NSCompoundPredicate(andPredicateWithSubpredicates: [
            HKQuery.predicateForWorkouts(with: .bowling),
            HKQuery.predicateForSamples(withStart: start.addingTimeInterval(-300), end: end.addingTimeInterval(300), options: [])
        ])
        let check = HKSampleQuery(sampleType: .workoutType(), predicate: workoutPred, limit: 1, sortDescriptors: nil) { [weak self] _, samples, _ in
            guard let self = self else {
                DispatchQueue.main.async { completion(["written": false, "reason": "cancelled"]) }
                return
            }
            if let list = samples, !list.isEmpty {
                DispatchQueue.main.async { completion(["written": false, "reason": "existing_workout"]) }
                return
            }
            let config = HKWorkoutConfiguration()
            config.activityType = .bowling
            config.locationType = .indoor
            let builder = HKWorkoutBuilder(healthStore: self.store, configuration: config, device: .local())
            builder.beginCollection(withStart: start) { started, _ in
                guard started else {
                    DispatchQueue.main.async { completion(["written": false, "reason": "begin_failed"]) }
                    return
                }
                let finishBlock = {
                    builder.endCollection(withEnd: end) { ended, _ in
                        guard ended else {
                            DispatchQueue.main.async { completion(["written": false, "reason": "end_failed"]) }
                            return
                        }
                        builder.finishWorkout { workout, _ in
                            DispatchQueue.main.async {
                                completion([
                                    "written": workout != nil,
                                    "calories": calories,
                                    "caloriesSource": caloriesSource
                                ])
                            }
                        }
                    }
                }
                if calories > 0, let calType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) {
                    let qty = HKQuantity(unit: .kilocalorie(), doubleValue: calories)
                    let sample = HKQuantitySample(type: calType, quantity: qty, start: start, end: end)
                    builder.add([sample]) { _, _ in finishBlock() }
                } else {
                    finishBlock()
                }
            }
        }
        store.execute(check)
    }
}
