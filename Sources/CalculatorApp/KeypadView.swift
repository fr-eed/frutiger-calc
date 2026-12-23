import CalculatorEngine
import SwiftUI

let keyRows: [[CalculatorKey]] = [
    [.allClear, .toggleSign, .percent, .binaryOperator(.divide)],
    [.digit(7), .digit(8), .digit(9), .binaryOperator(.multiply)],
    [.digit(4), .digit(5), .digit(6), .binaryOperator(.subtract)],
    [.digit(1), .digit(2), .digit(3), .binaryOperator(.add)],
    [.digit(0), .decimalPoint, .equals]
]

struct KeypadView: View {
    @State private var engine = CalculatorEngine()

    var body: some View {
        VStack(spacing: 16) {
            VStack(spacing: 0) {
                DisplayLine(text: engine.historyText, fontSize: 24, isDimmed: true)
                DisplayLine(text: engine.displayText, fontSize: 48, isDimmed: false)
            }

            GlassEffectContainer(spacing: 10) {
                Grid(horizontalSpacing: 10, verticalSpacing: 10) {
                    ForEach(keyRows, id: \.self) { row in
                        GridRow {
                            ForEach(row, id: \.self) { key in
                                let label = makeKeyLabel(for: key)
                                let columnSpan = key == .digit(0) ? 2 : 1

                                GlassKeyButton(label: label) {
                                    engine.pressKey(key)
                                }
                                .gridCellColumns(columnSpan)
                            }
                        }
                    }
                }
            }
        }
        .padding(16)
        .frame(width: 318)
    }
}

struct DisplayLine: View {
    let text: String
    let fontSize: CGFloat
    let isDimmed: Bool

    var body: some View {
        let rowHeight = fontSize * 1.2
        let textOpacity = isDimmed ? 0.6 : 1.0
        let smallestFontSize = fontSize * smallestTextScale

        ViewThatFits(in: .horizontal) {
            makeLineText(fontSize: smallestFontSize)
                .fixedSize()
                .hidden()
                .frame(maxWidth: .infinity, minHeight: rowHeight)
                .overlay(alignment: .trailing) {
                    makeLineText(fontSize: fontSize)
                        .minimumScaleFactor(smallestTextScale)
                }

            ScrollView(.horizontal) {
                makeLineText(fontSize: smallestFontSize)
                    .fixedSize()
            }
            .scrollIndicators(.hidden)
            .defaultScrollAnchor(.trailing)
        }
        .opacity(textOpacity)
        .frame(height: rowHeight)
        .padding(.horizontal, 8)
    }

    func makeLineText(fontSize: CGFloat) -> some View {
        Text(text)
            .font(.system(size: fontSize, weight: .light, design: .rounded))
            .monospacedDigit()
            .lineLimit(1)
    }
}

let smallestTextScale: CGFloat = 0.4

func makeKeyLabel(for key: CalculatorKey) -> String {
    switch key {
    case .digit(let digit):
        return String(digit)
    case .decimalPoint:
        return "."
    case .binaryOperator(let binaryOperator):
        return binaryOperator.symbol
    case .percent:
        return "%"
    case .toggleSign:
        return "+/-"
    case .allClear:
        return "AC"
    case .equals:
        return "="
    }
}
