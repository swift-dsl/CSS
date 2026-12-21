import DSL

/// Interface tokens as CSS custom properties: `--wc-color-surface`,
/// `--wc-font-body`, `--wc-size-m` (a `clamp()` when fluid),
/// `--wc-line-height`, `--wc-line-height-xl`, `--wc-radius-m`,
/// `--wc-radius-nesting`, `--wc-space-m`, `--wc-shadow-low`,
/// `--wc-duration-fast`, `--wc-easing`, `--wc-state-hover`,
/// `--wc-focus-width`, `--wc-layer-modal`, `--wc-glass-opacity`,
/// `--wc-scrim`, `--wc-weight-heading`, `--wc-tracking-xl`,
/// `--wc-label-size` (and `-font`, `-case`, `-weight`, `-tracking`),
/// `--wc-heading-style`, `--wc-measure`, `--wc-effect-selection`,
/// `--wc-layout-width`, `--wc-layout-gutter`, `--wc-type-chapter-size`
/// (and `-line-height`, `-tracking`, `-weight`, `-font` per role),
/// `--wc-section-gap`, `--wc-section-header`, `--wc-section-rule`.
/// Components read them through `value(_:)`, whose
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
        case labelFont
        case labelSize
        case labelCase
        case labelWeight
        case labelTracking
        case headingStyle
        case measure
        case effect(Theme.Tokens.Effect)
        /// The widest content (`--wc-layout-width`).
        case layoutWidth
        /// The side margin (`--wc-layout-gutter`, a `clamp()`).
        case layoutGutter
        /// A text role's property (`--wc-type-chapter-size`).
        case role(Theme.Tokens.Role, RoleProperty)
        /// Between sections (`--wc-section-gap`).
        case sectionGap
        /// Under a section's header (`--wc-section-header`).
        case sectionHeader
        /// The hairline between sections: `0px`, or `1px` when the
        /// language divides by a rule (`--wc-section-rule`).
        case sectionRule

        public enum RoleProperty:
            String,
            Sendable,
            Hashable,
            CaseIterable
        {
            case size
            case lineHeight = "line-height"
            case tracking
            case weight
            case font
        }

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
            case .labelFont: return "label-font"
            case .labelSize: return "label-size"
            case .labelCase: return "label-case"
            case .labelWeight: return "label-weight"
            case .labelTracking: return "label-tracking"
            case .headingStyle: return "heading-style"
            case .measure: return "measure"
            case .effect(let effect): return "effect-" + dashed(effect.rawValue)
            case .layoutWidth: return "layout-width"
            case .layoutGutter: return "layout-gutter"
            case .role(let role, let property): return "type-" + role.rawValue + "-" + property.rawValue
            case .sectionGap: return "section-gap"
            case .sectionHeader: return "section-header"
            case .sectionRule: return "section-rule"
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
                + [.labelFont, .labelSize, .labelCase, .labelWeight, .labelTracking, .headingStyle, .measure]
                + Theme.Tokens.Radius.allCases.map(Key.radius)
                + [.radiusNesting]
                + Theme.Tokens.Space.allCases.map(Key.space)
                + [.layoutWidth, .layoutGutter]
                + Theme.Tokens.Role.allCases.flatMap { role in RoleProperty.allCases.map { Key.role(role, $0) } }
                + [.sectionGap, .sectionHeader, .sectionRule]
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
        case .labelFont:
            return tokens.fonts[tokens.label.font]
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
        case .layoutWidth:
            return px(tokens.layout.width)
        case .layoutGutter:
            let layout = tokens.layout
            return "clamp(" + px(layout.gutterMin) + ", " + Self.number(layout.gutterViewport) + "vw, " + px(layout.gutterMax) + ")"
        case .role(let role, let property):
            guard let type = tokens.roles[role] else {
                return nil
            }
            switch property {
            case .size: return fluid(type.size, viewport: tokens.viewport)
            case .lineHeight: return Self.number(type.lineHeight)
            case .tracking: return Self.number(type.tracking) + "em"
            case .weight: return String(type.weight)
            case .font: return tokens.fonts[type.font]
            }
        case .sectionGap:
            return fluid(tokens.sections.gap, viewport: tokens.viewport)
        case .sectionHeader:
            return fluid(tokens.sections.header, viewport: tokens.viewport)
        case .sectionRule:
            return tokens.sections.ruled ? "1px" : "0px"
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

    /// `[data-tone="inverse"]`: the selector of a container in `tone`.
    static func toneSelector(
        _ tone: Theme.Tokens.Tone
    ) -> String {
        "[" + toneAttribute + "=\"" + tone.rawValue + "\"]"
    }

    /// The attribute a container sets to take a tone: `data-tone`.
    static let toneAttribute = "data-tone"

    /// A tone's declarations in `scheme`: every colour role, the effects
    /// drawn in them, and `color-scheme` for its ground (form controls
    /// and scrollbars follow a dark band).
    static func declarations(
        _ roles: Theme.Tokens.ToneRoles,
        scheme: Theme.Scheme,
        prefix: String = "wc"
    ) -> [CSSDeclaration] {
        let colors = roles.colors(scheme)
        let effects = roles.effects(scheme)
        let ground = colors[.surface].map { $0.oklch.lightness < 0.6 ? "dark" : "light" }

        return [ground.map { CSSDeclaration(property: .raw("color-scheme"), value: .raw($0)) }].compactMap { $0 }
            + Theme.Tokens.Color.allCases.compactMap { color in
                colors[color].map { CSSDeclaration(property: .custom(Key.color(color).variable(prefix: prefix)), value: .raw($0.hex)) }
            }
            + Theme.Tokens.Effect.allCases.compactMap { effect in
                effects[effect].map { CSSDeclaration(property: .custom(Key.effect(effect).variable(prefix: prefix)), value: .raw($0)) }
            }
    }

    /// One rule per tone `tokens` sets, in tone order. Its selector is
    /// the tone's under each of `scopes` (none: the tone alone; the dark
    /// scheme passes its toggles). The light rules also paint the
    /// container in the tone's surface and text, so `data-tone` alone
    /// makes a band; components inside read the redefined roles.
    ///
    /// A custom property declared on `:root` from a role
    /// (`--ink: var(--wc-color-text)`) keeps the root's value inside a
    /// tone: declare such aliases on `:root, [data-tone]` as well.
    static func toneRules(
        _ tokens: Theme.Tokens,
        scheme: Theme.Scheme,
        scopes: [String] = [],
        prefix: String = "wc"
    ) -> [CSSRule] {
        Theme.Tokens.Tone.allCases.compactMap { tone in
            guard let roles = tokens.tones[tone] else {
                return nil
            }
            // a band takes its tone from the language: `[data-band="quiet"]` is `[data-tone="soft"]`
            let own = [toneSelector(tone)] + Theme.Tokens.Sections.Band.allCases
                .filter { tokens.sections.tone($0) == tone }
                .map { "[" + bandAttribute + "=\"" + $0.rawValue + "\"]" }
            let selector = scopes.isEmpty
                ? own.joined(separator: ", ")
                : scopes.flatMap { scope in own.map { scope + " " + $0 } }.joined(separator: ", ")
            let paint = scheme == .light && scopes.isEmpty
                ? [
                    CSSDeclaration(property: .raw("background-color"), value: .raw("var(" + Key.color(.surface).variable(prefix: prefix).rawValue + ")")),
                    CSSDeclaration(property: .raw("color"), value: .raw("var(" + Key.color(.text).variable(prefix: prefix).rawValue + ")")),
                ]
                : []
            return CSSRule(
                selector: .raw(selector),
                declarations: declarations(roles, scheme: scheme, prefix: prefix) + paint
            )
        }
    }

    /// The attribute an element sets to take a text role: `data-type`.
    /// The role decides the look, the element the outline: `<h2
    /// data-type="minor">` in a footer, `<p data-type="statement">`.
    static let typeAttribute = "data-type"

    /// The attribute a section sets to take its place in the rhythm:
    /// `data-band` (`plain`, `quiet`, `loud`). The section's tone comes
    /// from the language (`Tokens.Sections.tone(_:)`): the tone rules
    /// select the band too, so a page never sets the band's `data-tone`.
    static let bandAttribute = "data-band"

    /// `[data-type="chapter"]`.
    static func typeSelector(
        _ role: Theme.Tokens.Role
    ) -> String {
        "[" + typeAttribute + "=\"" + role.rawValue + "\"]"
    }

    /// A role's type declarations: family, size, line height, tracking,
    /// weight, and the heading style for heading roles.
    static func type(
        _ role: Theme.Tokens.Role,
        prefix: String = "wc"
    ) -> [CSSDeclaration] {
        func read(_ property: Key.RoleProperty) -> CSSValue {
            .raw("var(" + Key.role(role, property).variable(prefix: prefix).rawValue + ")")
        }
        return [
            CSSDeclaration(property: .raw("font-family"), value: read(.font)),
            CSSDeclaration(property: .raw("font-size"), value: read(.size)),
            CSSDeclaration(property: .raw("line-height"), value: read(.lineHeight)),
            CSSDeclaration(property: .raw("letter-spacing"), value: read(.tracking)),
            CSSDeclaration(property: .raw("font-weight"), value: read(.weight)),
        ] + (role.isHeading
            ? [CSSDeclaration(property: .raw("font-style"), value: .raw("var(" + Key.headingStyle.variable(prefix: prefix).rawValue + ")"))]
            : [])
    }

    /// One rule per role (`[data-type="chapter"]`), and the bands: a
    /// section gap of padding, and the hairline between two bands.
    static func roleRules(
        prefix: String = "wc"
    ) -> [CSSRule] {
        func read(_ key: Key) -> String {
            "var(" + key.variable(prefix: prefix).rawValue + ")"
        }
        let band = "[" + bandAttribute + "]"
        return Theme.Tokens.Role.allCases.map { role in
            CSSRule(selector: .raw(typeSelector(role)), declarations: type(role, prefix: prefix))
        } + [
            CSSRule(
                selector: .raw(band),
                declarations: [CSSDeclaration(property: .raw("padding-block"), value: .raw(read(.sectionGap)))]
            ),
            CSSRule(
                selector: .raw(band + " + " + band),
                declarations: [CSSDeclaration(property: .raw("border-top"), value: .raw(read(.sectionRule) + " solid " + read(.color(.border_subtle))))]
            ),
        ]
    }

    /// The interface tokens alone, for a page pinned to the light scheme:
    /// `:root` with `color-scheme: light` and every light token, then the
    /// tones' light rules.
    static func lightStyleSheet(
        _ tokens: Theme.Tokens,
        prefix: String = "wc"
    ) -> CSSStyleSheet {
        CSSStyleSheet(
            rules: [
                CSSRule(
                    selector: .raw(":root"),
                    declarations: [CSSDeclaration(property: .raw("color-scheme"), value: .raw("light"))]
                        + declarations(tokens, scheme: .light, prefix: prefix)
                ),
            ] + toneRules(tokens, scheme: .light, prefix: prefix) + roleRules(prefix: prefix)
        )
    }

    /// The interface tokens for a page whose scheme a control chooses
    /// (`ThemeToggle`): light on `:root`, dark under
    /// `:root[data-theme="dark"]`, each with its `color-scheme` and its
    /// tones. `followsSystem` adds the system's dark preference for a root
    /// the control has not set to light, so without script the page
    /// follows the system; without it, the page stays light until chosen.
    static func toggledStyleSheet(
        _ tokens: Theme.Tokens,
        followsSystem: Bool = false,
        prefix: String = "wc"
    ) -> CSSStyleSheet {
        let dark = ":root[data-theme=\"dark\"]"
        let system = ":root:not([data-theme=\"light\"])"
        let darkDeclarations = [CSSDeclaration(property: .raw("color-scheme"), value: .raw("dark"))]
            + declarations(tokens, scheme: .dark, prefix: prefix)

        return CSSStyleSheet(
            rules: [
                CSSRule(
                    selector: .raw(":root"),
                    declarations: [CSSDeclaration(property: .raw("color-scheme"), value: .raw("light"))]
                        + declarations(tokens, scheme: .light, prefix: prefix)
                ),
            ] + toneRules(tokens, scheme: .light, prefix: prefix) + [
                CSSRule(selector: .raw(dark), declarations: darkDeclarations),
            ] + toneRules(tokens, scheme: .dark, scopes: [dark], prefix: prefix) + roleRules(prefix: prefix),
            media: followsSystem
                ? [
                    CSSMedia(
                        query: "(prefers-color-scheme: dark)",
                        rules: [CSSRule(selector: .raw(system), declarations: darkDeclarations)]
                            + toneRules(tokens, scheme: .dark, scopes: [system], prefix: prefix)
                    ),
                ]
                : []
        )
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
