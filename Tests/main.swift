import Foundation

var failures = 0
func check(_ name: String, _ actual: String, _ expected: String) {
    if actual == expected {
        print("PASS \(name): \(actual)")
    } else {
        print("FAIL \(name): got \(actual), expected \(expected)")
        failures += 1
    }
}

var e = CalculatorEngine()
e.inputDigit("7"); e.setOperation(.add); e.inputDigit("8"); e.equals()
check("7+8", e.display, "15")

e.clearAll()
e.inputDigit("9"); e.setOperation(.multiply); e.inputDigit("6"); e.equals()
check("9x6", e.display, "54")

e.clearAll()
e.inputDigit("1"); e.inputDigit("0"); e.setOperation(.divide); e.inputDigit("4"); e.equals()
check("10/4", e.display, "2.5")

e.clearAll()
e.inputDigit("5"); e.setOperation(.divide); e.inputDigit("0"); e.equals()
check("5/0 error", e.display, "Error")

e.clearAll()
e.inputDigit("2"); e.setOperation(.add); e.inputDigit("3"); e.setOperation(.multiply)
e.inputDigit("4"); e.equals()
check("chain 2+3x4 left-to-right", e.display, "20")

e.clearAll()
e.inputDigit("1"); e.inputDecimal(); e.inputDigit("5")
e.setOperation(.add); e.inputDigit("1"); e.inputDecimal(); e.inputDigit("5"); e.equals()
check("1.5+1.5", e.display, "3")

e.clearAll()
e.inputDigit("5"); e.inputDigit("0"); e.percent()
check("50%", e.display, "0.5")

e.clearAll()
e.inputDigit("5"); e.toggleSign()
check("toggle sign", e.display, "-5")

e.clearAll()
e.inputDigit("3"); e.setOperation(.add); e.inputDigit("2"); e.equals(); e.equals()
check("repeat equals 3+2+2", e.display, "7")

if failures > 0 {
    print("\(failures) test(s) FAILED")
    exit(1)
}
print("ALL TESTS PASSED")
