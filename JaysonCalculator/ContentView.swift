import SwiftUI

struct ContentView: View {
    @State private var engine = CalculatorEngine()

    private enum KeyKind { case function, digit, op, equals }
    private struct Key: Identifiable {
        let id = UUID()
        let label: String
        let kind: KeyKind
        let span: Int
        let action: (inout CalculatorEngine) -> Void
    }

    private var rows: [[Key]] {
        [
            [Key(label: "AC", kind: .function, span: 1) { $0.clearAll() },
             Key(label: "±", kind: .function, span: 1) { $0.toggleSign() },
             Key(label: "%", kind: .function, span: 1) { $0.percent() },
             Key(label: "÷", kind: .op, span: 1) { $0.setOperation(.divide) }],
            [Key(label: "7", kind: .digit, span: 1) { $0.inputDigit("7") },
             Key(label: "8", kind: .digit, span: 1) { $0.inputDigit("8") },
             Key(label: "9", kind: .digit, span: 1) { $0.inputDigit("9") },
             Key(label: "×", kind: .op, span: 1) { $0.setOperation(.multiply) }],
            [Key(label: "4", kind: .digit, span: 1) { $0.inputDigit("4") },
             Key(label: "5", kind: .digit, span: 1) { $0.inputDigit("5") },
             Key(label: "6", kind: .digit, span: 1) { $0.inputDigit("6") },
             Key(label: "−", kind: .op, span: 1) { $0.setOperation(.subtract) }],
            [Key(label: "1", kind: .digit, span: 1) { $0.inputDigit("1") },
             Key(label: "2", kind: .digit, span: 1) { $0.inputDigit("2") },
             Key(label: "3", kind: .digit, span: 1) { $0.inputDigit("3") },
             Key(label: "+", kind: .op, span: 1) { $0.setOperation(.add) }],
            [Key(label: "0", kind: .digit, span: 2) { $0.inputDigit("0") },
             Key(label: ".", kind: .digit, span: 1) { $0.inputDecimal() },
             Key(label: "=", kind: .equals, span: 1) { $0.equals() }],
        ]
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 14) {
                Spacer()
                VStack(alignment: .trailing, spacing: 6) {
                    Text(engine.expression.isEmpty ? " " : engine.expression)
                        .font(.system(size: 22, weight: .medium))
                        .foregroundColor(.gray)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                    Text(engine.prettyDisplay)
                        .font(.system(size: 76, weight: .light))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.35)
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.horizontal, 24)
                .gesture(DragGesture(minimumDistance: 24).onEnded { value in
                    if value.translation.width < -24 { engine.backspace() }
                })

                GeometryReader { geo in
                    let unit = (geo.size.width - 42) / 4
                    VStack(spacing: 14) {
                        ForEach(rows.indices, id: \.self) { r in
                            HStack(spacing: 14) {
                                ForEach(rows[r]) { key in
                                    keyButton(key, width: key.span == 2 ? unit * 2 + 14 : unit)
                                }
                            }
                        }
                    }
                }
                .frame(height: 78 * 5 + 14 * 4)
                Text("Jayson Calculator · sample build")
                    .font(.footnote)
                    .foregroundColor(.gray.opacity(0.7))
                    .padding(.top, 6)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 18)
        }
    }

    private func keyButton(_ key: Key, width: CGFloat) -> some View {
        Button {
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
            key.action(&engine)
        } label: {
            Text(key.label)
                .font(.system(size: 32, weight: .medium))
                .foregroundColor(foreground(for: key.kind))
                .frame(width: width, height: 78)
                .background(background(for: key.kind))
                .clipShape(RoundedRectangle(cornerRadius: 39))
        }
        .accessibilityLabel(accessibilityName(key.label))
    }

    private func background(for kind: KeyKind) -> Color {
        switch kind {
        case .function: return Color(white: 0.65)
        case .digit: return Color(white: 0.2)
        case .op, .equals: return .orange
        }
    }

    private func foreground(for kind: KeyKind) -> Color {
        kind == .function ? .black : .white
    }

    private func accessibilityName(_ label: String) -> String {
        switch label {
        case "AC": return "All clear"
        case "±": return "Toggle sign"
        case "%": return "Percent"
        case "÷": return "Divide"
        case "×": return "Multiply"
        case "−": return "Minus"
        case "+": return "Plus"
        case "=": return "Equals"
        case ".": return "Decimal point"
        default: return label
        }
    }
}
