import CalculatorEngine
import Testing

@Suite("Rules decided in stage 1.0.0")
struct StageRuleTests {
    @Test("add")
    func addsTwoNumbers() {
        let engine = pressKeys("2 + 3 =")

        #expect(engine.displayText == "5")
        #expect(engine.historyText == "2+3")
    }

    @Test("subtract")
    func subtractsTwoNumbers() {
        let engine = pressKeys("5 - 8 =")

        #expect(engine.displayText == "-3")
        #expect(engine.historyText == "5-8")
    }

    @Test("multiply")
    func multipliesTwoNumbers() {
        let engine = pressKeys("4 * 6 =")

        #expect(engine.displayText == "24")
        #expect(engine.historyText == "4*6")
    }

    @Test("divide")
    func dividesTwoNumbers() {
        let engine = pressKeys("8 / 2 =")

        #expect(engine.displayText == "4")
        #expect(engine.historyText == "8/2")
    }

    @Test("AC resets everything", arguments: ["2 + 3 AC", "2 + 3 = AC", "5 / 0 = AC", "5 0 % AC"])
    func resetsOnAllClear(keyNames: String) {
        let engine = pressKeys(keyNames)

        #expect(engine.displayText == "0")
        #expect(engine.historyText == "")
    }

    @Test("division by zero")
    func showsNotANumberOnDivisionByZero() {
        let engine = pressKeys("5 / 0 =")

        #expect(engine.displayText == "Not a number")
        #expect(engine.historyText == "5/0")
    }

    @Test("two rows: after equals the typed line moves up")
    func movesTypedLineToTopRowOnEquals() {
        let typingEngine = pressKeys("2 + 3")
        let finishedEngine = pressKeys("2 + 3 =")

        #expect(typingEngine.displayText == "2+3")
        #expect(typingEngine.historyText == "")
        #expect(finishedEngine.displayText == "5")
        #expect(finishedEngine.historyText == "2+3")
    }

    @Test("percent shows as typed")
    func showsPercentAsTyped() {
        let engine = pressKeys("5 0 %")

        #expect(engine.displayText == "50%")
        #expect(engine.historyText == "")
    }

    @Test("percent after + or - is a share of the running total")
    func resolvesPercentAfterAddOrSubtract() {
        let addingEngine = pressKeys("200 + 10 % =")
        let subtractingEngine = pressKeys("200 - 10 % =")

        #expect(addingEngine.displayText == "220")
        #expect(addingEngine.historyText == "200+10%")
        #expect(subtractingEngine.displayText == "180")
        #expect(subtractingEngine.historyText == "200-10%")
    }

    @Test("percent after * or / is a hundredth")
    func resolvesPercentAfterMultiplyOrDivide() {
        let multiplyingEngine = pressKeys("200 * 10 % =")
        let dividingEngine = pressKeys("200 / 10 % =")

        #expect(multiplyingEngine.displayText == "20")
        #expect(multiplyingEngine.historyText == "200*10%")
        #expect(dividingEngine.displayText == "2000")
        #expect(dividingEngine.historyText == "200/10%")
    }

    @Test("percent alone is a hundredth")
    func resolvesPercentAlone() {
        let engine = pressKeys("5 0 % =")

        #expect(engine.displayText == "0.5")
        #expect(engine.historyText == "50%")
    }
}
