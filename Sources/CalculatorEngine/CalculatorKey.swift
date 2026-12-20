public enum CalculatorKey: Hashable, Sendable {
    case digit(Int)
    case decimalPoint
    case binaryOperator(BinaryOperator)
    case percent
    case toggleSign
    case allClear
    case equals
}

public enum BinaryOperator: Hashable, Sendable {
    case add
    case subtract
    case multiply
    case divide

    public var symbol: String {
        switch self {
        case .add:
            return "+"
        case .subtract:
            return "-"
        case .multiply:
            return "*"
        case .divide:
            return "/"
        }
    }
}
