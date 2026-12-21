import CSS
import DSL
import TestFlows

@main
enum CSSTestFlowMain {
    static func main() async {
        await TestFlowCLI.run(
            suite:
                CSSFlowSuite.self
        )
    }
}

enum CSSFlowSuite:
    TestFlowRegistry
{
    static let title =
        "CSS semantic flows"

    static let flows:
        [TestFlow] =
    [
        selectorRoundTrip,
        siblingRoundTrip,
        selectorCanonicalization,
        rawSelectorBoundary,
        ruleRetention,
        declarationRoundTrip,
        compoundValueRetention,
        customPropertyRetention,
        animationIdentityRetention,
        contributionResolution,
        themeLowering,
        themeTokens,
    ]

    static let themeTokens =
        TestFlow(
            "theme-tokens",
            title:
                "Interface tokens lower to --wc-* properties; readers fall back to the standard",
            tags: [
                "css",
                "theme",
                "tokens",
            ]
        ) {
            Step(
                "lower a site theme over the standard"
            ) {
                let site = Theme.Tokens(
                    colors: [
                        .brand: ThemeColor(hex: 0x0F4C81),
                    ],
                    darkColors: [
                        .surface: ThemeColor(hex: 0x111827),
                    ],
                    radii: [
                        .m: 0.6,
                    ]
                )
                let theme = Theme(
                    tokens: Theme.Tokens.standard.merging(site)
                )

                let css = CSSTheme.styleSheet(
                    theme,
                    darkSelectors: ["html.dark-mode"]
                ).render(
                    options: .init()
                )

                try Expect.true(css.contains("--wc-color-brand: #0f4c81;"), "tokens.brand")
                try Expect.true(css.contains("--wc-color-surface-raised: #ffffff;"), "tokens.standard-kept")
                try Expect.true(css.contains("--wc-radius-m: 0.6rem;"), "tokens.radius")
                try Expect.true(css.contains("--wc-space-m: 1rem;"), "tokens.space")
                try Expect.true(css.contains("--wc-duration-fast: 120ms;"), "tokens.duration")
                try Expect.true(css.contains("--wc-line-height: 1.5;"), "tokens.line-height")
                try Expect.true(css.contains("html.dark-mode"), "tokens.dark-selector")
                try Expect.true(css.contains("--wc-color-surface: #111827;"), "tokens.dark-surface")
                try Expect.true(css.contains("--wc-state-hover: 0.08;"), "tokens.state")
                try Expect.true(css.contains("--wc-layer-modal: 400;"), "tokens.layer")
                try Expect.true(css.contains("--wc-focus-width: 2px;"), "tokens.focus")
                try Expect.true(css.contains("--wc-radius-nesting: 1;"), "tokens.nesting")
                try Expect.true(css.contains("--wc-shadow-low: 0 1px 2px rgba(0, 0, 0, .4);"), "tokens.dark-shadow")
            }

            Step(
                "lower a language: fluid sizes become clamp() between the viewport ends"
            ) {
                let language = Theme.Language(
                    typography: .init(
                        base: .init(min: 16, max: 18),
                        ratio: .init(min: 1.2, max: 1.25),
                        viewport: .init(min: 360, max: 1280)
                    )
                )
                let css = CSSTheme.styleSheet(Theme(tokens: language.tokens())).render(options: .init())

                // m: 16px at 360, 18px at 1280: slope 2/920 px per px
                try Expect.true(
                    css.contains("--wc-size-m: clamp(1rem, 0.9511rem + 0.2174vw, 1.125rem);"),
                    "language.fluid-body"
                )
                try Expect.true(css.contains("--wc-line-height-display:"), "language.line-heights")
                try Expect.true(css.contains("--wc-color-surface-overlay:"), "language.overlay")
                try Expect.equal(
                    CSSTheme.fluid(.init(1.5), viewport: .init()),
                    "1.5rem",
                    "language.fixed-size"
                )
            }

            Step(
                "lower the expressive fields: weights, tracking, label, measure, fluid spaces, effects"
            ) {
                let language = Theme.Language(
                    palette: .init(focus: .init(hex: 0xFFD24A), ink: .init(hex: 0x0B1B2E), text: .ink, action: .ink, glow: .init(strength: 1, grain: 0.4)),
                    typography: .init(
                        weights: .init(heading: 500),
                        tracking: .init(heading: -0.015, display: -0.03, label: 0.12),
                        label: .init(family: .mono),
                        headingStyle: .italic,
                        measure: 60
                    ),
                    spacing: .init(fluid: .init(min: 0.75, max: 1.25)),
                    states: .init(focus: .init(width: 3, offset: 3, style: .twoTone))
                )
                let css = CSSTheme.styleSheet(Theme(tokens: language.tokens())).render(options: .init())

                try Expect.true(css.contains("--wc-weight-heading: 500;"), "expressive.weight")
                try Expect.true(css.contains("--wc-tracking-display: -0.03em;"), "expressive.tracking")
                try Expect.true(css.contains("--wc-tracking-m: 0em;"), "expressive.body-tracking")
                try Expect.true(css.contains("--wc-label-case: uppercase;"), "expressive.label-case")
                try Expect.true(css.contains("--wc-label-tracking: 0.12em;"), "expressive.label-tracking")
                try Expect.true(css.contains("--wc-label-size: clamp("), "expressive.label-size")
                try Expect.true(css.contains("--wc-label-font: ui-monospace"), "expressive.label-font")
                for effect in ["glow", "glow-panel", "grain"] {
                    try Expect.true(css.contains("--wc-effect-\(effect): url(\"data:image/svg+xml,%3Csvg"), "expressive.\(effect)")
                }
                try Expect.true(css.contains("--wc-effect-figure: linear-gradient(100deg"), "expressive.figure")
                try Expect.true(css.contains("--wc-heading-style: italic;"), "expressive.heading-style")
                try Expect.true(css.contains("--wc-measure: 60ch;"), "expressive.measure")
                try Expect.true(css.contains("--wc-space-xl: clamp(1.5rem"), "expressive.fluid-space")
                try Expect.true(css.contains("--wc-color-action: #0b1b2e;"), "expressive.action")
                try Expect.true(css.contains("--wc-color-focus: #ffd24a;"), "expressive.focus-kept")
                try Expect.true(css.contains("--wc-effect-focus-halo: 0 0 0 3px #0b1b2e;"), "expressive.halo")
                try Expect.true(css.contains("--wc-effect-photo: linear-gradient("), "expressive.photo")
                try Expect.true(css.contains("--wc-effect-selection: 0 0 0 4px rgb("), "expressive.selection")
            }

            Step(
                "lower tones: a data-tone container redefines the roles and paints itself, in both schemes"
            ) {
                let language = Theme.Language(
                    palette: .init(ink: .init(hex: 0x0B1B2E), text: .ink, action: .ink)
                )
                let tokens = language.tokens()
                let css = CSSTheme.styleSheet(Theme(tokens: tokens), darkSelectors: ["html.dark-mode"]).render(options: .init())
                let ink = tokens.colors[.text]!.hex
                let page = tokens.colors[.surface]!.hex

                try Expect.true(css.contains("[data-tone=\"inverse\"], [data-band=\"loud\"] {"), "tones.selector-and-band")
                try Expect.true(css.contains("[data-tone=\"soft\"], [data-band=\"quiet\"]"), "bands.quiet-is-soft")
                try Expect.true(css.contains("[data-type=\"chapter\"] {"), "roles.rule")
                try Expect.true(css.contains("font-size: var(--wc-type-chapter-size)"), "roles.reads-tokens")
                try Expect.true(css.contains("--wc-section-gap: "), "sections.gap")
                try Expect.true(css.contains("--wc-color-surface: \(ink);"), "tones.inverse-ground-is-the-ink")
                try Expect.true(css.contains("background-color: var(--wc-color-surface);"), "tones.paints")
                try Expect.true(css.contains("color-scheme: dark;"), "tones.dark-ground")
                try Expect.true(css.contains("html.dark-mode [data-tone=\"inverse\"]"), "tones.dark-toggle")
                try Expect.true(css.contains(":root:not([data-theme=\"light\"]) [data-tone=\"brand\"]"), "tones.dark-system")
                try Expect.true(css.contains("[data-tone=\"base\"]"), "tones.base")

                let light = CSSTheme.lightStyleSheet(tokens).render(options: .init())
                try Expect.true(light.contains("color-scheme: light;"), "light.pinned")
                try Expect.true(light.contains("--wc-color-text: \(page);"), "light.inverse-ink-is-the-page")
                try Expect.false(light.contains("prefers-color-scheme"), "light.no-dark")

                let toggled = CSSTheme.toggledStyleSheet(tokens).render(options: .init())
                try Expect.true(toggled.contains(":root[data-theme=\"dark\"] {"), "toggled.dark-root")
                try Expect.true(toggled.contains("color-scheme: dark;"), "toggled.dark-scheme")
                try Expect.true(toggled.contains(":root[data-theme=\"dark\"] [data-tone=\"inverse\"]"), "toggled.dark-tones")
                try Expect.true(toggled.contains("--wc-color-surface: \(tokens.darkColors[.surface]!.hex);"), "toggled.dark-surface")
                try Expect.false(toggled.contains("prefers-color-scheme"), "toggled.no-system-rule")

                let system = CSSTheme.toggledStyleSheet(tokens, followsSystem: true).render(options: .init())
                try Expect.true(system.contains("prefers-color-scheme: dark"), "system.media")
                try Expect.true(system.contains(":root:not([data-theme=\"light\"]) [data-tone=\"inverse\"]"), "system.tones")
            }

            Step(
                "read a token with standard and legacy fallbacks"
            ) {
                try Expect.equal(
                    CSSTheme.value(.color(.text)).description,
                    "var(--wc-color-text, #1f2328)",
                    "tokens.value"
                )
                try Expect.equal(
                    CSSTheme.value(.color(.text_muted), legacy: "--muted-text-color").description,
                    "var(--wc-color-text-muted, var(--muted-text-color, #5f6b76))",
                    "tokens.legacy"
                )
            }
        }

    static let themeLowering =
        TestFlow(
            "theme-lowering",
            title:
                "A theme lowers to role custom properties with a dark scheme",
            tags: [
                "css",
                "theme",
            ]
        ) {
            Step(
                "lower light and dark tokens"
            ) {
                let ink = ThemeColor(
                    css: "#1d1d1f"
                )
                let paper = ThemeColor(
                    css: "rgb(245, 245, 247)"
                )
                let theme = Theme(
                    light: [
                        .body: .init(
                            foreground: ink,
                            spacing: 1
                        ),
                        .link: .init(
                            underline: true
                        ),
                    ],
                    dark: [
                        .body: .init(
                            foreground: paper
                        ),
                    ]
                )

                let css = CSSTheme.styleSheet(
                    theme
                ).render(
                    options: .init()
                )

                try Expect.true(
                    css.contains("--theme-body-fg: #1d1d1f;"),
                    "theme.light.foreground"
                )
                try Expect.true(
                    css.contains("--theme-body-spacing: 1lh;"),
                    "theme.light.spacing"
                )
                try Expect.true(
                    css.contains("--theme-link-decoration: underline;"),
                    "theme.light.decoration"
                )
                try Expect.true(
                    css.contains("@media (prefers-color-scheme: dark)"),
                    "theme.dark.media"
                )
                try Expect.true(
                    css.contains("--theme-body-fg: #f5f5f7;"),
                    "theme.dark.foreground"
                )
                try Expect.true(
                    css.contains(":root[data-theme=\"dark\"]"),
                    "theme.dark.toggle"
                )
                try Expect.equal(
                    CSSTheme.variable(
                        .init(rawValue: "markdown.heading.1"),
                        .weight
                    ).rawValue,
                    "--theme-markdown-heading-1-weight",
                    "theme.variable.name"
                )
            }
        }

    static let selectorRoundTrip =
        TestFlow(
            "selector-round-trip",
            title:
                "Typed selector identity survives serialization and parsing",
            tags: [
                "css",
                "selector",
                "semantic",
                "round-trip",
            ]
        ) {
            Step(
                "compose typed class and id selector"
            ) {
                let navigation =
                    HTMLClass<
                        SelectorNamespace
                    >(
                        "navigation"
                    )

                let active =
                    HTMLClass<
                        SelectorNamespace
                    >(
                        "active"
                    )

                let cta =
                    HTMLID<
                        SelectorNamespace
                    >(
                        "cta"
                    )

                let selector =
                    CSSSelector
                        .class(
                            navigation
                        )
                        .compound(
                            CSSSelector
                                .class(
                                    active
                                )
                        )
                        .pseudoClass(
                            "hover"
                        )
                        .child(
                            CSSSelector
                                .id(
                                    cta
                                )
                        )

                try Expect.equal(
                    selector.serialized,
                    ".navigation.active:hover > #cta",
                    "selector.serialized"
                )

                let parsed =
                    try CSSSelector(
                        parsing:
                            selector.serialized
                    )

                try Expect.equal(
                    parsed,
                    selector,
                    "selector.round-trip"
                )
            }

            Step(
                "retain recoverable CSS class and id identity"
            ) {
                let navigation =
                    HTMLClass<
                        SelectorNamespace
                    >(
                        "navigation"
                    )

                let cta =
                    HTMLID<
                        SelectorNamespace
                    >(
                        "cta"
                    )

                let selector =
                    CSSSelector
                        .class(
                            navigation
                        )
                        .child(
                            CSSSelector
                                .id(
                                    cta
                                )
                        )

                let groups =
                    selector
                        .symbolGroups
                    ?? []

                try Expect.equal(
                    groups.count,
                    1,
                    "selector.symbol-group-count"
                )

                guard
                    let group =
                        groups.first
                else {
                    throw
                        CSSFlowFailure
                            .missingSymbolGroup
                }

                try Expect.equal(
                    group
                        .classes
                        .contains(
                            navigation.erased
                        ),
                    true,
                    "selector.navigation-class"
                )

                try Expect.equal(
                    group
                        .ids
                        .contains(
                            cta.erased
                        ),
                    true,
                    "selector.cta-id"
                )

                try Expect.equal(
                    group.isPureClassOrID,
                    false,
                    "selector.combinator-is-not-simple-prune-target"
                )
            }
        }

    static let siblingRoundTrip =
        TestFlow(
            "selector-sibling-round-trip",
            title:
                "Adjacent and general sibling relations remain nested semantic combinators",
            tags: [
                "css",
                "selector",
                "sibling",
                "round-trip",
            ]
        ) {
            Step(
                "adjacent sibling"
            ) {
                let selector =
                    CSSSelector
                        .class(
                            "item"
                        )
                        .sibling(
                            .adjacent,
                            CSSSelector
                                .class(
                                    "label"
                                )
                        )

                try Expect.equal(
                    selector.serialized,
                    ".item + .label",
                    "selector.sibling.adjacent.serialized"
                )

                let parsed =
                    try CSSSelector(
                        parsing:
                            selector.serialized
                    )

                try Expect.equal(
                    parsed,
                    selector,
                    "selector.sibling.adjacent.round-trip"
                )
            }

            Step(
                "general sibling"
            ) {
                let selector =
                    CSSSelector
                        .class(
                            "item"
                        )
                        .sibling(
                            .general,
                            CSSSelector
                                .class(
                                    "label"
                                )
                        )

                try Expect.equal(
                    selector.serialized,
                    ".item ~ .label",
                    "selector.sibling.general.serialized"
                )

                let parsed =
                    try CSSSelector(
                        parsing:
                            selector.serialized
                    )

                try Expect.equal(
                    parsed,
                    selector,
                    "selector.sibling.general.round-trip"
                )
            }
        }

    static let selectorCanonicalization =
        TestFlow(
            "selector-canonicalization",
            title:
                "Parsed selector syntax stabilizes through canonical serialization",
            tags: [
                "css",
                "selector",
                "parser",
                "canonicalization",
            ]
        ) {
            Step(
                "canonicalize spacing and selector groups"
            ) {
                let first =
                    try CSSSelector(
                        parsing:
                            "  .one,#two > .three  "
                    )

                try Expect.equal(
                    first.serialized,
                    ".one, #two > .three",
                    "selector.canonical-text"
                )

                let second =
                    try CSSSelector(
                        parsing:
                            first.serialized
                    )

                try Expect.equal(
                    second,
                    first,
                    "selector.canonical-round-trip"
                )
            }
        }

    static let rawSelectorBoundary =
        TestFlow(
            "selector-raw-boundary",
            title:
                "Unsupported selector syntax remains an explicit raw escape hatch",
            tags: [
                "css",
                "selector",
                "raw",
                "serialization-frontier",
            ]
        ) {
            Step(
                "unsupported syntax stays raw"
            ) {
                let selector =
                    CSSSelector.raw(
                        "[data-state='open']"
                    )

                try Expect.equal(
                    selector.serialized,
                    "[data-state='open']",
                    "selector.raw.serialized"
                )

                let parsed =
                    try? CSSSelector(
                        parsing:
                            selector.serialized
                    )

                try Expect.equal(
                    parsed == nil,
                    true,
                    "selector.raw.unsupported-parser"
                )
            }

            Step(
                "parseable raw syntax normalizes semantically"
            ) {
                let raw =
                    CSSSelector.raw(
                        ".button"
                    )

                let structured =
                    CSSSelector.class(
                        "button"
                    )

                try Expect.equal(
                    raw,
                    structured,
                    "selector.raw.structured-equivalence"
                )
            }
        }

    static let ruleRetention =
        TestFlow(
            "selector-rule-retention",
            title:
                "Rules and stylesheet operations consume retained selector semantics",
            tags: [
                "css",
                "selector",
                "rule",
                "pruning",
                "merge",
            ]
        ) {
            Step(
                "typed DSL selector survives into CSSRule"
            ) {
                let used =
                    HTMLClass<
                        SelectorNamespace
                    >(
                        "used"
                    )

                let rule =
                    CSS.rule(
                        used,
                        CSS.decl(
                            "color",
                            "green"
                        )
                    )

                try Expect.equal(
                    rule.selector,
                    CSSSelector.class(
                        used
                    ),
                    "rule.selector"
                )
            }

            Step(
                "pruning consumes selector semantics"
            ) {
                let sheet =
                    CSSStyleSheet(
                        rules: [
                            CSS.rule(
                                CSSSelector.class(
                                    "used"
                                ),
                                CSS.decl(
                                    "color",
                                    "green"
                                )
                            ),

                            CSS.rule(
                                CSSSelector.class(
                                    "unused"
                                ),
                                CSS.decl(
                                    "color",
                                    "red"
                                )
                            ),

                            CSS.rule(
                                CSSSelector
                                    .class(
                                        "unused"
                                    )
                                    .pseudoClass(
                                        "hover"
                                    ),
                                CSS.decl(
                                    "color",
                                    "blue"
                                )
                            ),

                            CSS.rule(
                                ".raw-unused",
                                CSS.decl(
                                    "display",
                                    "none"
                                )
                            ),
                        ]
                    )

                let rendered =
                    sheet.render(
                        options:
                            CSSRenderOptions(
                                usedClassNames: [
                                    "used",
                                ],
                                unreferenced:
                                    .drop,
                                mergeDuplicateSelectors:
                                    false
                            )
                    )

                try Expect.equal(
                    rendered.contains(
                        ".used {"
                    ),
                    true,
                    "render.used-selector"
                )

                try Expect.equal(
                    rendered.contains(
                        ".unused {"
                    ),
                    false,
                    "render.unused-selector"
                )

                try Expect.equal(
                    rendered.contains(
                        ".unused:hover {"
                    ),
                    true,
                    "render.complex-selector-conservative"
                )

                try Expect.equal(
                    rendered.contains(
                        ".raw-unused {"
                    ),
                    false,
                    "render.parseable-raw-selector"
                )
            }

            Step(
                "duplicate merging uses semantic selector equality"
            ) {
                let sheet =
                    CSSStyleSheet(
                        rules: [
                            CSS.rule(
                                ".same",
                                CSS.decl(
                                    "color",
                                    "red"
                                )
                            ),

                            CSS.rule(
                                CSSSelector.class(
                                    "same"
                                ),
                                CSS.decl(
                                    "display",
                                    "block"
                                )
                            ),
                        ]
                    )
                    .mergingDuplicateSelectors()

                try Expect.equal(
                    sheet.rules.count,
                    1,
                    "merge.selector-count"
                )

                try Expect.equal(
                    sheet
                        .rules[
                            0
                        ]
                        .declarations
                        .count,
                    2,
                    "merge.declaration-count"
                )
            }
        }

    static let declarationRoundTrip =
        TestFlow(
            "declaration-round-trip",
            title:
                "CSS declarations retain custom-property and variable-reference semantics",
            tags: [
                "css",
                "declaration",
                "variable",
                "round-trip",
            ]
        ) {
            Step(
                "retain typed custom-property identity"
            ) {
                let surface =
                    CSSVariable<
                        SelectorNamespace
                    >(
                        "surface"
                    )

                let base =
                    CSSVariable<
                        SelectorNamespace
                    >(
                        "base"
                    )

                let fallback =
                    CSSVariable<
                        SelectorNamespace
                    >(
                        "fallback"
                    )

                let declaration =
                    CSS.decl(
                        surface,
                        CSS.variable(
                            base,
                            fallback:
                                CSS.variable(
                                    fallback,
                                    fallback:
                                        "#ffffff"
                                )
                        )
                    )

                try Expect.equal(
                    declaration.property,
                    CSSProperty.custom(
                        surface.erased
                    ),
                    "declaration.custom-property"
                )

                try Expect.equal(
                    declaration
                        .value
                        .variableReferences
                        .map(
                            \.rawValue
                        ),
                    [
                        "--base",
                        "--fallback",
                    ],
                    "declaration.variable-references"
                )

                try Expect.equal(
                    declaration.serialized,
                    "--surface: var(--base, var(--fallback, #ffffff));",
                    "declaration.serialized"
                )
            }

            Step(
                "serialize and parse back into the same declaration"
            ) {
                let original =
                    try CSSDeclaration(
                        parsing:
                            "--surface: var(--base, var(--fallback, #ffffff));"
                    )

                let reparsed =
                    try CSSDeclaration(
                        parsing:
                            original.serialized
                    )

                try Expect.equal(
                    reparsed,
                    original,
                    "declaration.round-trip"
                )
            }

            Step(
                "ordinary properties remain ordinary CSS syntax"
            ) {
                let declaration =
                    try CSSDeclaration(
                        parsing:
                            "display: grid;"
                    )

                try Expect.equal(
                    declaration.property,
                    CSSProperty.raw(
                        "display"
                    ),
                    "declaration.raw-property"
                )

                try Expect.equal(
                    declaration
                        .value
                        .variableReferences
                        .isEmpty,
                    true,
                    "declaration.raw-value-has-no-variable-reference"
                )
            }
        }

    static let compoundValueRetention =
        TestFlow(
            "compound-value-retention",
            title:
                "CSS variable identity survives inside larger interpolated values",
            tags: [
                "css",
                "value",
                "variable",
                "interpolation",
            ]
        ) {
            Step(
                "retain variable reference inside border syntax"
            ) {
                let border =
                    CSSVariable<
                        SelectorNamespace
                    >(
                        "border"
                    )

                let declaration =
                    CSS.decl(
                        "border",
                        "1px solid \(cssvar(border, fallback: "rgba(15, 23, 42, 0.10)"))"
                    )

                try Expect.equal(
                    declaration.serialized,
                    "border: 1px solid var(--border, rgba(15, 23, 42, 0.10));",
                    "compound-value.serialized"
                )

                try Expect.equal(
                    declaration
                        .value
                        .variableReferences,
                    [
                        border.erased,
                    ],
                    "compound-value.variable-reference"
                )
            }

            Step(
                "parse embedded variable syntax from raw CSS"
            ) {
                let value =
                    try CSSValue(
                        parsing:
                            "calc(100% - var(--space, 16px))"
                    )

                try Expect.equal(
                    value.serialized,
                    "calc(100% - var(--space, 16px))",
                    "compound-value.parsed-serialization"
                )

                try Expect.equal(
                    value
                        .variableReferences
                        .map(
                            \.rawValue
                        ),
                    [
                        "--space",
                    ],
                    "compound-value.parsed-reference"
                )
            }

            Step(
                "quoted var syntax remains literal text"
            ) {
                let value =
                    try CSSValue(
                        parsing:
                            #"url("var(--not-a-reference)")"#
                    )

                try Expect.equal(
                    value
                        .variableReferences
                        .isEmpty,
                    true,
                    "compound-value.quoted-reference"
                )
            }
        }

    static let customPropertyRetention =
        TestFlow(
            "custom-property-retention",
            title:
                "Stylesheet profiling reads retained custom-property semantics without reparsing property names",
            tags: [
                "css",
                "custom-property",
                "stylesheet",
                "semantic",
            ]
        ) {
            Step(
                "extract semantic custom property"
            ) {
                let surface =
                    CSSVariable<
                        SelectorNamespace
                    >(
                        "surface"
                    )

                let base =
                    CSSVariable<
                        SelectorNamespace
                    >(
                        "base"
                    )

                let sheet =
                    CSSStyleSheet(
                        rules: [
                            CSS.rule(
                                CSSSelector.raw(
                                    ":root"
                                ),
                                CSS.decl(
                                    surface,
                                    CSS.variable(
                                        base,
                                        fallback:
                                            "#ffffff"
                                    )
                                ),
                                CSS.decl(
                                    "color",
                                    "red"
                                )
                            ),
                        ]
                    )

                let properties =
                    sheet.customProperties()

                try Expect.equal(
                    properties.count,
                    1,
                    "custom-property.count"
                )

                guard
                    let property =
                        properties.first
                else {
                    throw
                        CSSFlowFailure
                            .missingCustomProperty
                }

                try Expect.equal(
                    property.name,
                    surface.erased,
                    "custom-property.name"
                )

                try Expect.equal(
                    property.value,
                    CSS.variable(
                        base,
                        fallback:
                            "#ffffff"
                    ),
                    "custom-property.value"
                )

                try Expect.equal(
                    property.selector,
                    CSSSelector.raw(
                        ":root"
                    ),
                    "custom-property.selector"
                )
            }
        }


    static let animationIdentityRetention =
        TestFlow(
            "animation-identity-retention",
            title:
                "Animation names and keyframe selectors remain semantic until serialization",
            tags: [
                "css",
                "animation",
                "keyframes",
                "semantic",
            ]
        ) {
            Step(
                "retain keyframe animation identity"
            ) {
                let fade:
                    CSSAnimationName =
                        "fade-in"

                let keyframes =
                    CSS.keyframes(
                        fade
                    ) {
                        CSS.from {
                            CSS.decl(
                                "opacity",
                                "0"
                            )
                        }

                        CSS.pct(
                            50
                        ) {
                            CSS.decl(
                                "opacity",
                                "0.5"
                            )
                        }

                        CSS.to {
                            CSS.decl(
                                "opacity",
                                "1"
                            )
                        }
                    }

                try Expect.equal(
                    keyframes.name,
                    fade,
                    "keyframes.name"
                )

                try Expect.equal(
                    keyframes
                        .steps
                        .map(
                            \.selector
                        ),
                    [
                        .from,
                        .percentage(
                            50
                        ),
                        .to,
                    ],
                    "keyframes.selectors"
                )
            }

            Step(
                "retain animation reference inside shorthand value"
            ) {
                let fade:
                    CSSAnimationName =
                        "fade-in"

                let declaration =
                    CSS.decl(
                        "animation",
                        "\(fade) 140ms ease both"
                    )

                try Expect.equal(
                    declaration
                        .value
                        .animationReferences,
                    [
                        fade,
                    ],
                    "animation.references"
                )

                try Expect.equal(
                    declaration.serialized,
                    "animation: fade-in 140ms ease both;",
                    "animation.serialized"
                )
            }

            Step(
                "retain animation-name reference as a direct value"
            ) {
                let fade:
                    CSSAnimationName =
                        "fade-in"

                let declaration =
                    CSS.decl(
                        "animation-name",
                        CSS.animation(
                            fade
                        )
                    )

                try Expect.equal(
                    declaration
                        .value
                        .animationReferences,
                    [
                        fade,
                    ],
                    "animation-name.references"
                )

                try Expect.equal(
                    declaration.serialized,
                    "animation-name: fade-in;",
                    "animation-name.serialized"
                )
            }

            Step(
                "string keyframe conveniences still become semantic"
            ) {
                let keyframes =
                    CSS.keyframes(
                        "legacy-fade"
                    ) {
                        CSS.step(
                            "50%"
                        ) {
                            CSS.decl(
                                "opacity",
                                "0.5"
                            )
                        }
                    }

                try Expect.equal(
                    keyframes.name,
                    CSSAnimationName(
                        "legacy-fade"
                    ),
                    "keyframes.string-name"
                )

                try Expect.equal(
                    keyframes
                        .steps[
                            0
                        ]
                        .selector,
                    .percentage(
                        50
                    ),
                    "keyframes.string-selector"
                )
            }

            Step(
                "render only at the terminal CSS boundary"
            ) {
                let fade:
                    CSSAnimationName =
                        "fade-in"

                let sheet =
                    CSSStyleSheet(
                        rules: [
                            CSS.rule(
                                ".target",
                                CSS.decl(
                                    "animation",
                                    "\(fade) 140ms ease both"
                                )
                            ),
                        ],
                        keyframes: [
                            CSS.keyframes(
                                fade
                            ) {
                                CSS.from {
                                    CSS.decl(
                                        "opacity",
                                        "0"
                                    )
                                }

                                CSS.to {
                                    CSS.decl(
                                        "opacity",
                                        "1"
                                    )
                                }
                            },
                        ]
                    )

                let rendered =
                    sheet.render()

                try Expect.equal(
                    rendered.contains(
                        "@keyframes fade-in {"
                    ),
                    true,
                    "animation.rendered-keyframes"
                )

                try Expect.equal(
                    rendered.contains(
                        "animation: fade-in 140ms ease both;"
                    ),
                    true,
                    "animation.rendered-reference"
                )
            }
        }


    static let contributionResolution =
        TestFlow(
            "contribution-resolution",
            title:
                "CSS dependency identity resolves without erasing rich contribution structure",
            tags: [
                "css",
                "contribution",
                "identity",
                "resolution",
            ]
        ) {
            Step(
                "deduplicate equivalent repeated identity"
            ) {
                let navigation =
                    CSS.contribution(
                        ContributionIdentity
                            .navigation
                    ) {
                        CSS.rule(
                            ".navigation",
                            CSS.decl(
                                "display",
                                "flex"
                            )
                        )
                    }

                let unresolved =
                    CSS.contributions {
                        navigation
                        navigation

                        CSS.contribution(
                            ContributionIdentity
                                .table
                        ) {
                            CSS.rule(
                                ".table",
                                CSS.decl(
                                    "width",
                                    "100%"
                                )
                            )
                        }
                    }

                try Expect.equal(
                    unresolved
                        .contributions
                        .count,
                    3,
                    "contributions.unresolved-count"
                )

                let resolved =
                    try unresolved
                        .resolve()

                try Expect.equal(
                    resolved
                        .identifiers
                        .map(
                            \.rawValue
                        ),
                    [
                        "navigation",
                        "table",
                    ],
                    "contributions.resolved-order"
                )

                try Expect.equal(
                    resolved
                        .contributions
                        .count,
                    2,
                    "contributions.resolved-count"
                )
            }

            Step(
                "reject conflicting repeated identity"
            ) {
                let first =
                    CSS.contribution(
                        ContributionIdentity
                            .navigation
                    ) {
                        CSS.rule(
                            ".navigation",
                            CSS.decl(
                                "display",
                                "flex"
                            )
                        )
                    }

                let conflicting =
                    CSS.contribution(
                        ContributionIdentity
                            .navigation
                    ) {
                        CSS.rule(
                            ".navigation",
                            CSS.decl(
                                "display",
                                "grid"
                            )
                        )
                    }

                do {
                    _ =
                        try CSSContributions(
                            [
                                first,
                                conflicting,
                            ]
                        )
                        .resolve()

                    throw
                        CSSFlowFailure
                            .expectedContributionConflict
                } catch
                    let error
                        as CSSContributionResolutionError
                {
                    try Expect.equal(
                        error,
                        .conflicting(
                            identifier:
                                ContributionIdentity
                                    .navigation
                                    .cssContributionIdentifier
                        ),
                        "contributions.conflict"
                    )
                }
            }

            Step(
                "retain rich content after resolution"
            ) {
                let contribution =
                    CSS.contribution(
                        ContributionIdentity
                            .navigation
                    ) {
                        CSS.rule(
                            CSSSelector
                                .class(
                                    "navigation"
                                )
                                .pseudoClass(
                                    "hover"
                                ),
                            CSS.decl(
                                "opacity",
                                "0.9"
                            )
                        )
                    }

                let resolved =
                    try CSSContributions(
                        [
                            contribution,
                        ]
                    )
                    .resolve()

                guard
                    let retained =
                        resolved[
                            ContributionIdentity
                                .navigation
                        ]
                else {
                    throw
                        CSSFlowFailure
                            .missingContribution
                }

                try Expect.equal(
                    retained.content,
                    contribution.content,
                    "contributions.rich-content"
                )

                try Expect.equal(
                    retained
                        .content
                        .units
                        .count,
                    1,
                    "contributions.rich-unit-count"
                )
            }

            Step(
                "scope remains selection not identity"
            ) {
                let interactive:
                    ScopeIdentifier =
                        "interactive"

                let contribution =
                    CSS.contribution(
                        ContributionIdentity
                            .navigation
                    ) {
                        CSS.rule(
                            ".navigation",
                            CSS.decl(
                                "display",
                                "flex"
                            )
                        )

                        CSS.bundle(
                            interactive
                        ) {
                            CSS.rule(
                                ".navigation-expanded",
                                CSS.decl(
                                    "display",
                                    "block"
                                )
                            )
                        }
                    }

                let resolved =
                    try CSSContributions(
                        [
                            contribution,
                        ]
                    )
                    .resolve()

                let unscoped =
                    resolved
                        .collected(
                            .unscoped
                        )
                        .render()

                let all =
                    resolved
                        .collected(
                            .all
                        )
                        .render()

                try Expect.equal(
                    unscoped.contains(
                        ".navigation {"
                    ),
                    true,
                    "contributions.scope.unscoped-base"
                )

                try Expect.equal(
                    unscoped.contains(
                        ".navigation-expanded {"
                    ),
                    false,
                    "contributions.scope.unscoped-excludes-scoped"
                )

                try Expect.equal(
                    all.contains(
                        ".navigation-expanded {"
                    ),
                    true,
                    "contributions.scope.all-includes-scoped"
                )

                try Expect.equal(
                    resolved
                        .identifiers,
                    [
                        ContributionIdentity
                            .navigation
                            .cssContributionIdentifier,
                    ],
                    "contributions.identity-independent-from-scope"
                )
            }

            Step(
                "nested unresolved collections compose before resolution"
            ) {
                let shared =
                    CSS.contributions {
                        CSS.contribution(
                            ContributionIdentity
                                .navigation
                        ) {
                            CSS.rule(
                                ".navigation",
                                CSS.decl(
                                    "display",
                                    "flex"
                                )
                            )
                        }
                    }

                let composed =
                    CSS.contributions {
                        shared
                        shared

                        CSS.contribution(
                            ContributionIdentity
                                .table
                        ) {
                            CSS.rule(
                                ".table",
                                CSS.decl(
                                    "width",
                                    "100%"
                                )
                            )
                        }
                    }

                try Expect.equal(
                    composed
                        .contributions
                        .count,
                    3,
                    "contributions.composed-unresolved-count"
                )

                let resolved =
                    try composed
                        .resolve()

                try Expect.equal(
                    resolved
                        .identifiers
                        .map(
                            \.rawValue
                        ),
                    [
                        "navigation",
                        "table",
                    ],
                    "contributions.composed-resolved-order"
                )
            }
        }

}

private enum SelectorNamespace {}

private enum ContributionIdentity:
    String,
    CSSContributionIdentifying
{
    case navigation
    case table
}

private enum CSSFlowFailure:
    Error
{
    case missingSymbolGroup
    case missingCustomProperty
    case missingContribution
    case expectedContributionConflict
}
