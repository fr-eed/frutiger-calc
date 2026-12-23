import CalculatorEngine
import Testing

@Suite("Rules in the code, named by no stage item")
struct UnnamedRuleTests {
    @Test("multiply and divide bind before add and subtract")
    func bindsMultiplyAndDivideFirst() {
        let multiplyingEngine = pressKeys("2 + 3 * 4 =")
        let dividingEngine = pressKeys("10 - 8 / 2 =")

        #expect(multiplyingEngine.displayText == "14")
        #expect(dividingEngine.displayText == "6")
    }

    @Test("a second operator replaces the first")
    func replacesOperatorWithSecondOne() {
        let engine = pressKeys("2 + * 3 =")

        #expect(engine.displayText == "6")
        #expect(engine.historyText == "2*3")
    }

    @Test("equals right after an operator does nothing")
    func ignoresEqualsAfterOperator() {
        let engine = pressKeys("2 + =")

        #expect(engine.displayText == "2+")
        #expect(engine.historyText == "")
    }

    @Test("decimal point starts with a zero, a second point is ignored")
    func typesDecimalPoint() {
        let engine = pressKeys(". 5 . 2")

        #expect(engine.displayText == "0.52")
    }

    @Test("sign toggle, ignored on zero")
    func togglesSign() {
        let negativeEngine = pressKeys("5 +/-")
        let positiveEngine = pressKeys("5 +/- +/-")
        let zeroEngine = pressKeys("0 +/-")

        #expect(negativeEngine.displayText == "-5")
        #expect(positiveEngine.displayText == "5")
        #expect(zeroEngine.displayText == "0")
    }

    @Test("a digit after the percent sign is ignored")
    func ignoresDigitAfterPercentSign() {
        let engine = pressKeys("5 % 3")

        #expect(engine.displayText == "5%")
    }

    @Test("a digit after a result starts a new line and clears the top row")
    func startsNewLineAfterResult() {
        let engine = pressKeys("2 + 3 = 7")

        #expect(engine.displayText == "7")
        #expect(engine.historyText == "")
    }

    @Test("results are rounded to 8 decimal places")
    func roundsResultToEightPlaces() {
        let roundedDownEngine = pressKeys("1 / 3 =")
        let roundedUpEngine = pressKeys("2 / 3 =")

        #expect(roundedDownEngine.displayText == "0.33333333")
        #expect(roundedUpEngine.displayText == "0.66666667")
    }
}
