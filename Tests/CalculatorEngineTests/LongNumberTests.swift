import CalculatorEngine
import Testing

@Suite("A number longer than 20 characters is shown in E form")
struct LongNumberTests {
    @Test("a number of 20 characters is shown in full")
    func showsTwentyCharactersInFull() {
        let engine = pressKeys("12345678901234567890")

        #expect(engine.displayText == "12345678901234567890")
    }

    @Test("a typed number of 21 characters switches to E form")
    func shortensTypedNumber() {
        let engine = pressKeys("123456789012345678901")

        #expect(engine.displayText == "1.23456789E+20")
    }

    @Test("the E form has 8 decimals, then the exponent")
    func showsEightDecimalsAndExponent() {
        let engine = pressKeys("123456789012345678901234567890")

        #expect(engine.displayText == "1.23456789E+29")
    }

    @Test("a long result is not truncated")
    func shortensLongResult() {
        let engine = pressKeys("9999999999 * 9999999999 * 9999999999 =")

        #expect(engine.displayText == "1E+30")
        #expect(engine.historyText == "9999999999*9999999999*9999999999")
    }

    @Test("a long result with decimals")
    func shortensLongResultWithDecimals() {
        let engine = pressKeys("12345678901234567890 + 0.5 =")

        #expect(engine.displayText == "1.23456789E+19")
        #expect(engine.historyText == "12345678901234567890+0.5")
    }

    @Test("a long operand is shortened inside the typed line and in the top row")
    func shortensOperandInsideLine() {
        let typingEngine = pressKeys("123456789012345678901 + 5")
        let finishedEngine = pressKeys("123456789012345678901 + 5 =")

        #expect(typingEngine.displayText == "1.23456789E+20+5")
        #expect(finishedEngine.displayText == "1.23456789E+20")
        #expect(finishedEngine.historyText == "1.23456789E+20+5")
    }

    @Test("a long number keeps its exact value behind the E form")
    func computesWithExactValue() {
        let engine = pressKeys("123456789012345678901 - 123456789012345678900 =")

        #expect(engine.displayText == "1")
    }

    @Test("a long negative number")
    func shortensNegativeNumber() {
        let engine = pressKeys("123456789012345678901 +/-")

        #expect(engine.displayText == "-1.23456789E+20")
    }

    @Test("a long small number gets a negative exponent")
    func shortensSmallNumber() {
        let engine = pressKeys("0.0000000000000000000012")

        #expect(engine.displayText == "1.2E-21")
    }

    @Test("a long number with a percent sign")
    func shortensPercentNumber() {
        let engine = pressKeys("123456789012345678901 %")

        #expect(engine.displayText == "1.23456789E+20%")
    }

    @Test("a line of short numbers has no limit")
    func showsLongLineOfShortNumbersInFull() {
        let engine = pressKeys("1 + 2 + 3 + 4 + 5 + 6 + 7 + 8 + 9 + 10 + 11")

        #expect(engine.displayText == "1+2+3+4+5+6+7+8+9+10+11")
    }
}
