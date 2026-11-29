import DSL

/// Interface tokens as CSS custom properties: `--wc-color-surface`,
/// `--wc-font-body`, `--wc-size-m`, `--wc-radius-m`, `--wc-space-m`,
/// `--wc-shadow-low`, `--wc-duration-fast`, `--wc-easing`,
/// `--wc-line-height`. Components read them through `value(_:)`, whose
/// fallback is the standard token, so a component renders without a theme;
/// a site's theme sheet sets them on `:root`. A component's own tokens are
/// `--wc-<block>-<name>`, defaulting to these.
public extension CSSTheme {
    enum Key:
        Sendable,
        Hashable
    {
        case color(Theme.Tokens.Color)
        case font(Theme.Tokens.Font)
        case size(Theme.Tokens.Size)
        case radius(Theme.Tokens.Radius)
        case space(Theme.Tokens.Space)
        case shadow(Theme.Tokens.Shadow)
        case duration(Theme.Tokens.Duration)
        case easing
        case lineHeight

        /// `--wc-color-surface-raised`.
        public func variable(
            prefix: String = "wc"
        ) -> AnyCSSVariable {
            AnyCSSVariable("--" + prefix + "-" + name)
        }

        var name: String {
            func dashed(_ raw: String) -> String {
                raw.split(separator: "_").joined(separator: "-")
            }

            switch self {
            case .color(let color): return "color-" + dashed(color.rawValue)
            case .font(let font): return "font-" + font.rawValue
            case .size(let size): return "size-" + size.rawValue
            case .radius(let radius): return "radius-" + radius.rawValue
            case .space(let space): return "space-" + space.rawValue
            case .shadow(let shadow): return "shadow-" + shadow.rawValue
            case .duration(let duration): return "duration-" + duration.rawValue
            case .easing: return "easing"
            case .lineHeight: return "line-height"
            }
        }

        /// Every key, in contract order.
        public static var all: [Key] {
            Theme.Tokens.Color.allCases.map(Key.color)
                + Theme.Tokens.Font.allCases.map(Key.font)
                + Theme.Tokens.Size.allCases.map(Key.size)
                + [.lineHeight]
                + Theme.Tokens.Radius.allCases.map(Key.radius)
                + Theme.Tokens.Space.allCases.map(Key.space)
                + Theme.Tokens.Shadow.allCases.map(Key.shadow)
                + Theme.Tokens.Duration.allCases.map(Key.duration)
                + [.easing]
        }
    }

    /// `var(--wc-<key>, <standard value>)`. `legacy` names an older custom
    /// property to fall back to first, for components moving onto the
    /// contract while sites still set the old name.
    static func value(
        _ key: Key,
        legacy: String? = nil,
        prefix: String = "wc"
    ) -> CSSValue {
        let standard = raw(key, in: .standard, scheme: .light).map(CSSValue.raw)
        let fallback = legacy.map { CSSValue.variable(AnyCSSVariable($0), fallback: standard) } ?? standard

        return .variable(
            key.variable(prefix: prefix),
            fallback: fallback
        )
    }

    /// The token's CSS text in `tokens` for `scheme`; nil when unset.
    static func raw(
        _ key: Key,
        in tokens: Theme.Tokens,
        scheme: Theme.Scheme
    ) -> String? {
        func rem(_ value: Double?) -> String? {
            value.map { Self.number($0) + "rem" }
        }

        switch key {
        case .color(let color):
            return tokens.color(color, scheme: scheme)?.hex
        case .font(let font):
            return tokens.fonts[font]
        case .size(let size):
            return rem(tokens.sizes[size])
        case .radius(let radius):
            return rem(tokens.radii[radius])
        case .space(let space):
            return rem(tokens.spaces[space])
        case .shadow(let shadow):
            return tokens.shadows[shadow]
        case .duration(let duration):
            return tokens.durations[duration].map { "\($0)ms" }
        case .easing:
            return tokens.easing
        case .lineHeight:
            return Self.number(tokens.lineHeight)
        }
    }

    /// The token declarations: every key `tokens` sets for the light
    /// scheme, or only the colours the dark scheme changes.
    static func declarations(
        _ tokens: Theme.Tokens,
        scheme: Theme.Scheme,
        prefix: String = "wc"
    ) -> [CSSDeclaration] {
        Key.all.compactMap { key in
            let value: String?

            switch (scheme, key) {
            case (.light, _):
                value = raw(key, in: tokens, scheme: .light)
            case (.dark, .color(let color)):
                value = tokens.darkColors[color]?.hex
            case (.dark, _):
                value = nil
            }

            return value.map { value in
                CSSDeclaration(
                    property: .custom(key.variable(prefix: prefix)),
                    value: .raw(value)
                )
            }
        }
    }

    /// `1`, `0.875`, `1.5`: no trailing zeros.
    private static func number(
        _ value: Double
    ) -> String {
        if value == value.rounded() {
            return String(Int(value))
        }

        var text = String(value)
        while text.hasSuffix("0") { text.removeLast() }
        return text
    }
}
