import Foundation

public struct CalculatorEngine: Sendable {
    public private(set) var historyText: String = ""

    var entryText: String = "0"
    var entryPhase: EntryPhase = .showingResult
    var operandTexts: [String] = []
    var operators: [BinaryOperator] = []

    public init() {}

    public var displayText: String {
        var line = ""

        for (index, operandText) in operandTexts.enumerated() {
            let operatorSymbol = operators[index].symbol

            line += CalculatorEngine.shortenOperandText(operandText)
            line += operatorSymbol
        }

        if entryPhase != .afterOperator {
            line += CalculatorEngine.shortenOperandText(entryText)
        }

        return line
    }

    public mutating func pressKey(_ key: CalculatorKey) {
        switch key {
        case .digit(let digit):
            appendDigit(digit)
        case .decimalPoint:
            appendDecimalPoint()
        case .binaryOperator(let binaryOperator):
            applyBinaryOperator(binaryOperator)
        case .percent:
            applyPercent()
        case .toggleSign:
            toggleEntrySign()
        case .allClear:
            self = CalculatorEngine()
        case .equals:
            computeResult()
        }
    }

    mutating func appendDigit(_ digit: Int) {
        let digitText = String(digit)
        let followsPercentSign = entryPhase == .typing && entryText.hasSuffix("%")

        if followsPercentSign {
            return
        }

        if entryPhase == .showingResult {
            historyText = ""
        }

        let startsNewNumber = entryPhase != .typing || entryText == "0"

        if startsNewNumber {
            entryText = digitText
        } else {
            entryText += digitText
        }

        entryPhase = .typing
    }

    mutating func appendDecimalPoint() {
        if entryPhase == .showingResult {
            historyText = ""
        }

        if entryPhase != .typing {
            entryText = "0."
            entryPhase = .typing
            return
        }

        let hasDecimalPoint = entryText.contains(".")
        let hasPercentSign = entryText.hasSuffix("%")

        if !hasDecimalPoint && !hasPercentSign {
            entryText += "."
        }
    }

    mutating func applyBinaryOperator(_ binaryOperator: BinaryOperator) {
        if entryPhase == .afterOperator {
            let lastIndex = operators.count - 1
            operators[lastIndex] = binaryOperator
            return
        }

        let entryValue = Decimal(string: entryText)
        let committedText = entryValue == nil ? "0" : entryText

        operandTexts.append(committedText)
        operators.append(binaryOperator)

        historyText = ""
        entryPhase = .afterOperator
    }

    mutating func applyPercent() {
        let entryValue = Decimal(string: entryText)
        let hasPercentSign = entryText.hasSuffix("%")
        let canTakePercent = entryPhase != .afterOperator && entryValue != nil && !hasPercentSign

        if !canTakePercent {
            return
        }

        entryText += "%"
        historyText = ""
        entryPhase = .typing
    }

    mutating func toggleEntrySign() {
        if entryPhase == .afterOperator {
            return
        }

        let entryOperand = CalculatorEngine.readOperandValue(entryText)

        if entryOperand.value == 0 {
            return
        }

        if entryText.hasPrefix("-") {
            entryText.removeFirst()
        } else {
            entryText = "-" + entryText
        }
    }

    mutating func computeResult() {
        if entryPhase == .afterOperator {
            return
        }

        let typedLine = displayText
        let allOperandTexts = operandTexts + [entryText]
        let result = CalculatorEngine.evaluateExpression(operandTexts: allOperandTexts, operators: operators)

        if let result {
            entryText = CalculatorEngine.formatDisplayText(result)
        } else {
            entryText = "Not a number"
        }

        historyText = typedLine
        operandTexts = []
        operators = []
        entryPhase = .showingResult
    }

    static func readOperandValue(_ operandText: String) -> (value: Decimal, isPercent: Bool) {
        let isPercent = operandText.hasSuffix("%")
        let numberText = isPercent ? String(operandText.dropLast()) : operandText
        let parsedValue = Decimal(string: numberText)
        let value = parsedValue ?? 0

        return (value, isPercent)
    }

    static func evaluateExpression(operandTexts: [String], operators: [BinaryOperator]) -> Decimal? {
        let firstText = operandTexts[0]
        let firstOperand = readOperandValue(firstText)
        let firstValue = firstOperand.isPercent ? firstOperand.value / 100 : firstOperand.value

        var total: Decimal = 0
        var term = firstValue
        var termSign: Decimal = 1

        for (index, binaryOperator) in operators.enumerated() {
            let rightText = operandTexts[index + 1]
            let rightOperand = readOperandValue(rightText)
            let hundredth = rightOperand.value / 100

            switch binaryOperator {
            case .add, .subtract:
                total += termSign * term

                term = rightOperand.isPercent ? total * hundredth : rightOperand.value
                termSign = binaryOperator == .add ? 1 : -1
            case .multiply:
                let factor = rightOperand.isPercent ? hundredth : rightOperand.value

                term = term * factor
            case .divide:
                let divisor = rightOperand.isPercent ? hundredth : rightOperand.value

                if divisor == 0 {
                    return nil
                }

                term = term / divisor
            }
        }

        total += termSign * term

        return total
    }

    static func formatDisplayText(_ value: Decimal) -> String {
        let roundedValue = roundToEightPlaces(value)

        return roundedValue.description
    }

    static func roundToEightPlaces(_ value: Decimal) -> Decimal {
        var unroundedValue = value
        var roundedValue = Decimal()

        NSDecimalRound(&roundedValue, &unroundedValue, 8, .plain)

        return roundedValue
    }

    static func shortenOperandText(_ operandText: String) -> String {
        let isPercent = operandText.hasSuffix("%")
        let numberText = isPercent ? String(operandText.dropLast()) : operandText
        let percentSuffix = isPercent ? "%" : ""

        if numberText.count <= longestPlainNumberLength {
            return operandText
        }

        guard let value = Decimal(string: numberText) else {
            return operandText
        }

        let exponentText = formatExponentText(value)

        return exponentText + percentSuffix
    }

    static func formatExponentText(_ value: Decimal) -> String {
        if value == 0 {
            return "0"
        }

        var mantissa = value.magnitude
        var exponent = 0

        while mantissa >= 10 {
            mantissa /= 10
            exponent += 1
        }

        while mantissa < 1 {
            mantissa *= 10
            exponent -= 1
        }

        var roundedMantissa = roundToEightPlaces(mantissa)

        if roundedMantissa >= 10 {
            roundedMantissa /= 10
            exponent += 1
        }

        let valueSign = value < 0 ? "-" : ""
        let exponentSign = exponent < 0 ? "-" : "+"
        let exponentDigits = String(exponent.magnitude)

        return valueSign + roundedMantissa.description + "E" + exponentSign + exponentDigits
    }
}

let longestPlainNumberLength = 20

enum EntryPhase: Sendable {
    case typing
    case afterOperator
    case showingResult
}
