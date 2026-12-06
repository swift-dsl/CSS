import DSL

/// Interface tokens as CSS custom properties: `--wc-color-surface`,
/// `--wc-font-body`, `--wc-size-m` (a `clamp()` when fluid),
/// `--wc-line-height`, `--wc-line-height-xl`, `--wc-radius-m`,
/// `--wc-radius-nesting`, `--wc-space-m`, `--wc-shadow-low`,
/// `--wc-duration-fast`, `--wc-easing`, `--wc-state-hover`,
/// `--wc-focus-width`, `--wc-layer-modal`, `--wc-glass-opacity`,
/// `--wc-scrim`, `--wc-weight-heading`, `--wc-tracking-xl`,
/// `--wc-label-size` (and `-case`, `-weight`, `-tracking`),
/// `--wc-heading-style`, `--wc-measure`, `--wc-effect-selection`. Components read them through `value(_:)`, whose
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
        case lineHeightOf(Theme.Tokens.Size)
        case radiusNesting
        case state(Theme.Tokens.State)
        case focusWidth
        case focusOffset
        case layer(Theme.Tokens.Layer)
        case glassOpacity
        case glassBlur
        case scrim
        case weight(Theme.Tokens.Weight)
        case tracking(Theme.Tokens.Size)
        case labelSize
        case labelCase
        case labelWeight
        case labelTracking
        case headingStyle
        case measure
        case effect(Theme.Tokens.Effect)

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
            case .lineHeightOf(let size): return "line-height-" + size.rawValue
            case .radiusNesting: return "radius-nesting"
            case .state(let state): return "state-" + state.rawValue
            case .focusWidth: return "focus-width"
            case .focusOffset: return "focus-offset"
            case .layer(let layer): return "layer-" + layer.rawValue
            case .glassOpacity: return "glass-opacity"
            case .glassBlur: return "glass-blur"
            case .scrim: return "scrim"
            case .weight(let weight): return "weight-" + weight.rawValue
            case .tracking(let size): return "tracking-" + size.rawValue
            case .labelSize: return "label-size"
            case .labelCase: return "label-case"
            case .labelWeight: return "label-weight"
            case .labelTracking: return "label-tracking"
            case .headingStyle: return "heading-style"
            case .measure: return "measure"
            case .effect(let effect): return "effect-" + dashed(effect.rawValue)
            }
        }

        /// Every key, in contract order.
        public static var all: [Key] {
            Theme.Tokens.Color.allCases.map(Key.color)
                + Theme.Tokens.Font.allCases.map(Key.font)
                + Theme.Tokens.Size.allCases.map(Key.size)
                + [.lineHeight]
                + Theme.Tokens.Size.allCases.map(Key.lineHeightOf)
                + Theme.Tokens.Weight.allCases.map(Key.weight)
                + Theme.Tokens.Size.allCases.map(Key.tracking)
                + [.labelSize, .labelCase, .labelWeight, .labelTracking, .headingStyle, .measure]
                + Theme.Tokens.Radius.allCases.map(Key.radius)
                + [.radiusNesting]
                + Theme.Tokens.Space.allCases.map(Key.space)
                + Theme.Tokens.Shadow.allCases.map(Key.shadow)
                + Theme.Tokens.Duration.allCases.map(Key.duration)
                + [.easing]
                + Theme.Tokens.State.allCases.map(Key.state)
                + [.focusWidth, .focusOffset]
                + Theme.Tokens.Layer.allCases.map(Key.layer)
                + [.glassOpacity, .glassBlur, .scrim]
                + Theme.Tokens.Effect.allCases.map(Key.effect)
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

        func px(_ value: Double) -> String {
            Self.number(value) + "px"
        }

        switch key {
        case .color(let color):
            return tokens.color(color, scheme: scheme)?.hex
        case .font(let font):
            return tokens.fonts[font]
        case .size(let size):
            return tokens.sizes[size].map { fluid($0, viewport: tokens.viewport) }
        case .radius(let radius):
            return rem(tokens.radii[radius])
        case .space(let space):
            return tokens.spaces[space].map { fluid($0, viewport: tokens.viewport) }
        case .shadow(let shadow):
            return tokens.shadow(shadow, scheme: scheme)
        case .duration(let duration):
            return tokens.durations[duration].map { "\($0)ms" }
        case .easing:
            return tokens.easing
        case .lineHeight:
            return Self.number(tokens.lineHeight)
        case .lineHeightOf(let size):
            return tokens.lineHeights[size].map(Self.number)
        case .radiusNesting:
            return Self.number(tokens.radiusNesting)
        case .state(let state):
            return tokens.states[state].map(Self.number)
        case .focusWidth:
            return px(tokens.focusRing.width)
        case .focusOffset:
            return px(tokens.focusRing.offset)
        case .layer(let layer):
            return tokens.layers[layer].map { String($0) }
        case .glassOpacity:
            return Self.number(tokens.glass.opacity)
        case .glassBlur:
            return px(tokens.glass.blur)
        case .scrim:
            return Self.number(tokens.scrim)
        case .weight(let weight):
            return tokens.weights[weight].map { String($0) }
        case .tracking(let size):
            return tokens.tracking[size].map { Self.number($0) + "em" }
        case .labelSize:
            return tokens.sizes[tokens.label.size].map { fluid($0, viewport: tokens.viewport) }
        case .labelCase:
            return tokens.label.uppercase ? "uppercase" : "none"
        case .labelWeight:
            return String(tokens.label.weight)
        case .labelTracking:
            return Self.number(tokens.label.tracking) + "em"
        case .headingStyle:
            return tokens.headingStyle
        case .measure:
            return Self.number(tokens.measure) + "ch"
        case .effect(let effect):
            return tokens.effect(effect, scheme: scheme)
        }
    }

    /// `1rem`, or for a fluid size `clamp(min, intercept + slope·vw, max)`
    /// between the viewport's ends.
    static func fluid(
        _ size: Theme.Tokens.Fluid,
        viewport: Theme.Tokens.Viewport
    ) -> String {
        guard !size.isFixed, viewport.maximum > viewport.minimum else {
            return number(size.maximum) + "rem"
        }

        let minimum = size.minimum * 16
        let maximum = size.maximum * 16
        let slope = (maximum - minimum) / (viewport.maximum - viewport.minimum)
        let intercept = minimum - slope * viewport.minimum

        return "clamp("
            + number(size.minimum) + "rem, "
            + number(intercept / 16) + "rem + " + number(slope * 100) + "vw, "
            + number(size.maximum) + "rem)"
    }

    /// The token declarations: every key `tokens` sets for the light
    /// scheme, or only the colours, shadows and effects the dark scheme
    /// changes.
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
            case (.dark, .shadow(let shadow)):
                value = tokens.darkShadows[shadow]
            case (.dark, .effect(let effect)):
                value = tokens.darkEffects[effect]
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

    /// `1`, `0.875`, `1.5`: four decimals at most, no trailing zeros.
    private static func number(
        _ value: Double
    ) -> String {
        let value = (value * 10_000).rounded() / 10_000
        if value == value.rounded() {
            return String(Int(value))
        }

        var text = String(value)
        while text.hasSuffix("0") { text.removeLast() }
        return text
    }
}
