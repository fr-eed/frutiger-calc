import CalculatorEngine

func readKeys(from keyNames: String) -> [CalculatorKey] {
    let tokens = keyNames.split(separator: " ")
    var keys: [CalculatorKey] = []

    for token in tokens {
        if token == "AC" {
            keys.append(.allClear)
            continue
        }

        if token == "+/-" {
            keys.append(.toggleSign)
            continue
        }

        for character in token {
            let key = readKey(from: character)

            keys.append(key)
        }
    }

    return keys
}

func readKey(from character: Character) -> CalculatorKey {
    if let digit = character.wholeNumberValue {
        return .digit(digit)
    }

    switch character {
    case ".":
        return .decimalPoint
    case "+":
        return .binaryOperator(.add)
    case "-":
        return .binaryOperator(.subtract)
    case "*":
        return .binaryOperator(.multiply)
    case "/":
        return .binaryOperator(.divide)
    case "%":
        return .percent
    case "=":
        return .equals
    default:
        fatalError("unknown key name: \(character)")
    }
}

func pressKeys(_ keyNames: String) -> CalculatorEngine {
    let keys = readKeys(from: keyNames)
    var engine = CalculatorEngine()

    for key in keys {
        engine.pressKey(key)
    }

    return engine
}
