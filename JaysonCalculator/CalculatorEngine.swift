import Foundation

enum CalcOp: String {
    case add = "+"
    case subtract = "−"
    case multiply = "×"
    case divide = "÷"

    func apply(_ a: Double, _ b: Double) -> Double? {
        switch self {
        case .add: return a + b
        case .subtract: return a - b
        case .multiply: return a * b
        case .divide: return b == 0 ? nil : a / b
        }
    }
}

/// Pure calculator logic — no SwiftUI, so it can be unit-tested with plain swiftc.
struct CalculatorEngine {
    private(set) var display: String = "0"
    private(set) var expression: String = ""
    private var accumulator: Double? = nil
    private var pendingOp: CalcOp? = nil
    private var typingNewNumber = true
    private var lastOp: CalcOp? = nil
    private var lastOperand: Double? = nil
    private(set) var isError = false

    private var currentValue: Double { Double(display) ?? 0 }

    mutating func inputDigit(_ digit: String) {
        if isError { clearAll() }
        if typingNewNumber {
            display = digit
            typingNewNumber = false
        } else {
            let digits = display.filter { $0.isNumber }.count
            guard digits < 12 else { return }
            display = (display == "0") ? digit : display + digit
        }
    }

    mutating func inputDecimal() {
        if isError { clearAll() }
        if typingNewNumber {
            display = "0."
            typingNewNumber = false
        } else if !display.contains(".") {
            display += "."
        }
    }

    mutating func setOperation(_ op: CalcOp) {
        if isError { return }
        if let acc = accumulator, let pending = pendingOp, !typingNewNumber {
            guard let result = pending.apply(acc, currentValue) else { return setError() }
            accumulator = result
            display = Self.format(result)
        } else {
            accumulator = currentValue
        }
        pendingOp = op
        typingNewNumber = true
        expression = "\(Self.format(accumulator ?? 0)) \(op.rawValue)"
    }

    mutating func equals() {
        if isError { return }
        if let acc = accumulator, let pending = pendingOp {
            let operand = currentValue
            guard let result = pending.apply(acc, operand) else { return setError() }
            expression = "\(Self.format(acc)) \(pending.rawValue) \(Self.format(operand)) ="
            lastOp = pending
            lastOperand = operand
            display = Self.format(result)
            accumulator = nil
            pendingOp = nil
            typingNewNumber = true
        } else if let op = lastOp, let operand = lastOperand {
            // Repeat last operation on repeated "=" taps, like iOS Calculator.
            let base = currentValue
            guard let result = op.apply(base, operand) else { return setError() }
            expression = "\(Self.format(base)) \(op.rawValue) \(Self.format(operand)) ="
            display = Self.format(result)
            typingNewNumber = true
        }
    }

    mutating func clearAll() {
        display = "0"
        expression = ""
        accumulator = nil
        pendingOp = nil
        lastOp = nil
        lastOperand = nil
        typingNewNumber = true
        isError = false
    }

    mutating func toggleSign() {
        if isError || currentValue == 0 { return }
        display = display.hasPrefix("-") ? String(display.dropFirst()) : "-" + display
    }

    mutating func percent() {
        if isError { return }
        display = Self.format(currentValue / 100)
        typingNewNumber = true
    }

    mutating func backspace() {
        if isError { clearAll(); return }
        guard !typingNewNumber else { return }
        display = String(display.dropLast())
        if display.isEmpty || display == "-" { display = "0"; typingNewNumber = true }
    }

    private mutating func setError() {
        display = "Error"
        expression = "Cannot divide by zero"
        accumulator = nil
        pendingOp = nil
        typingNewNumber = true
        isError = true
    }

    static func format(_ value: Double) -> String {
        if value == value.rounded() && abs(value) < 1e12 {
            return String(Int64(value))
        }
        var s = String(format: "%.10g", value)
        if s.contains("e") || s.contains("E") {
            s = String(format: "%.6g", value)
        }
        return s
    }

    /// Display with thousands separators for readability.
    var prettyDisplay: String {
        if isError { return display }
        let parts = display.split(separator: ".", omittingEmptySubsequences: false)
        guard let intPart = parts.first, let value = Double(intPart) else { return display }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        let grouped = formatter.string(from: NSNumber(value: value)) ?? String(intPart)
        if parts.count > 1 {
            return grouped + "." + parts[1]
        }
        return display.hasSuffix(".") ? grouped + "." : grouped
    }
}
