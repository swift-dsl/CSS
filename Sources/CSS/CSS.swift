import Foundation
import Indentation
import DSL

public struct CSSStyleSheet: Sendable, Equatable {
    public var rules: [CSSRule]
    public var media: [CSSMedia]
    public var keyframes: [CSSKeyframes]

    public var rules_metasection: [CSSRuleMetaSection]? = nil
    public var media_metasection: [CSSMediaMetaSection]? = nil
    public var keyframes_metasection: [CSSKeyframesMetaSection]? = nil

    public init(
        rules: [CSSRule],
        media: [CSSMedia] = [],
        keyframes: [CSSKeyframes] = []
    ) {
        self.rules = rules
        self.media = media
        self.keyframes = keyframes
    }

    public init(
        rules: [CSSRuleMetaSection],
        media: [CSSMediaMetaSection] = [],
        keyframes: [CSSKeyframesMetaSection] = []
    ) {
        self.rules_metasection = rules
        self.media_metasection = media
        self.keyframes_metasection = keyframes

        self.rules = rules.flatMap(\.items)
        self.media = media.flatMap(\.items)
        self.keyframes = keyframes.flatMap(\.items)
    }

    /// Merge multiple stylesheets into a single sheet, preserving order.
    // public static func merged(_ sheets: [CSSStyleSheet]) -> CSSStyleSheet {
    //     var allRules: [CSSRule] = []
    //     var allMedia: [CSSMedia] = []
    //     var allKeyframes: [CSSKeyframes] = []

    //     allRules.reserveCapacity(sheets.reduce(0) { $0 + $1.rules.count })
    //     allMedia.reserveCapacity(sheets.reduce(0) { $0 + $1.media.count })
    //     allKeyframes.reserveCapacity(sheets.reduce(0) { $0 + $1.keyframes.count })

    //     for sheet in sheets {
    //         allRules.append(contentsOf: sheet.rules)
    //         allMedia.append(contentsOf: sheet.media)
    //         allKeyframes.append(contentsOf: sheet.keyframes)
    //     }

    //     return CSSStyleSheet(
    //         rules: allRules,
    //         media: allMedia,
    //         keyframes: allKeyframes
    //     )
    // }

    public static func merged(_ sheets: [CSSStyleSheet]) -> CSSStyleSheet {
        var allRules: [CSSRule] = []
        var allMedia: [CSSMedia] = []
        var allKeyframes: [CSSKeyframes] = []

        allRules.reserveCapacity(sheets.reduce(0) { $0 + $1.rules.count })
        allMedia.reserveCapacity(sheets.reduce(0) { $0 + $1.media.count })
        allKeyframes.reserveCapacity(sheets.reduce(0) { $0 + $1.keyframes.count })

        var allRuleMeta: [CSSRuleMetaSection] = []
        var allMediaMeta: [CSSMediaMetaSection] = []
        var allKeyframesMeta: [CSSKeyframesMetaSection] = []

        var hasRuleMeta = false
        var hasMediaMeta = false
        var hasKeyframesMeta = false

        for sheet in sheets {
            allRules.append(contentsOf: sheet.rules)
            allMedia.append(contentsOf: sheet.media)
            allKeyframes.append(contentsOf: sheet.keyframes)

            if let meta = sheet.rules_metasection {
                hasRuleMeta = true
                allRuleMeta.append(contentsOf: meta)
            }

            if let meta = sheet.media_metasection {
                hasMediaMeta = true
                allMediaMeta.append(contentsOf: meta)
            }

            if let meta = sheet.keyframes_metasection {
                hasKeyframesMeta = true
                allKeyframesMeta.append(contentsOf: meta)
            }
        }

        var merged = CSSStyleSheet(
            rules: allRules,
            media: allMedia,
            keyframes: allKeyframes
        )

        merged.rules_metasection =
            hasRuleMeta ? allRuleMeta : nil
        merged.media_metasection =
            hasMediaMeta ? allMediaMeta : nil
        merged.keyframes_metasection =
            hasKeyframesMeta ? allKeyframesMeta : nil

        return merged
    }

    /// Convenience: create a stylesheet by merging several others.
    public init(_ sheets: [CSSStyleSheet]) {
        self = CSSStyleSheet.merged(sheets)
    }

    /// Convenience: varargs merge.
    public init(_ sheets: CSSStyleSheet...) {
        self = CSSStyleSheet.merged(sheets)
    }

    /// Convenience: array overload
    public init(nested sheets: [[CSSStyleSheet]]) {
        let s = sheets.flatMap { $0 }
        self = CSSStyleSheet.merged(s)
    }

    public init(nested sheets: [CSSStyleSheet]...) {
        let s = sheets.flatMap { $0 }
        self = CSSStyleSheet.merged(s)
    }
}

extension CSSStyleSheet {
    public func render(
        options: CSSRenderOptions = CSSRenderOptions()
    ) -> String {
        let sheet = 
            options.mergeDuplicateSelectors ? self.mergingDuplicateSelectors() : self

        var out = ""
        var used_selector_cache: [CSSSelector: SelectorUsage] = [:]

        func appendRule(_ rule: CSSRule, _ baseIndentTimes: Int) {
            let decision = decide(rule: rule, options: options, cache: &used_selector_cache)

            switch decision {
            case .keep:
                out += renderRule(rule, options: options, times: baseIndentTimes)

            case .commented:
                let rendered = renderRule(rule, options: options, times: baseIndentTimes)
                out += "/* @pruneable */\n"
                out += "/* __UNUSED_RULE_START__ */\n"
                out += rendered
                out += "/* __UNUSED_RULE_END__ */\n\n"

            case .drop:
                break
            }
        }

        // top-level rules
        for rule in sheet.rules {
            appendRule(rule, 0)
        }

        // keyframes (never pruned for now)
        for kf in sheet.keyframes {
            out += renderKeyframes(kf, options: options)
        }

        // media blocks
        for m in sheet.media {
            let renderedMedia = renderMedia(m, options: options, cache: &used_selector_cache)
            if !renderedMedia.isEmpty {
                out += renderedMedia
            }
        }

        if options.ensureTrailingNewline, !out.hasSuffix("\n") {
            out.append("\n")
        }

        return out
    }

    private func renderRule(
        _ rule: CSSRule,
        options: CSSRenderOptions,
        times: Int
    ) -> String {
        let indentation = options.indentStep
        var out = ""

        let selectorLine = "\(rule.selector.serialized) {"
        if times > 0 {
            out += selectorLine.indent(indentation, times: times)
        } else {
            out += selectorLine
        }
        out += "\n"

        let declTimes = times + 1
        for decl in rule.declarations {
            out += decl.serialized.indent(indentation, times: declTimes)
            out += "\n"
        }

        let closing = "}"
        if times > 0 {
            out += closing.indent(indentation, times: times)
        } else {
            out += closing
        }
        out += "\n\n"

        return out
    }

    private func renderKeyframes(
        _ keyframes: CSSKeyframes,
        options: CSSRenderOptions
    ) -> String {
        let indentation = options.indentStep
        var out = ""

        // @keyframes line
        out += "@keyframes \(keyframes.name.serialized) {\n"

        for step in keyframes.steps {
            out += renderKeyframeStep(step, indentation: indentation, times: 1)
        }

        out += "}\n\n"
        return out
    }

    private func renderKeyframeStep(
        _ step: CSSKeyframeStep,
        indentation: Int,
        times: Int
    ) -> String {
        var out = ""

        // selector line, e.g. "from {" or "50% {"
        let selectorLine = "\(step.selector.serialized) {"
        if times > 0 {
            out += selectorLine.indent(indentation, times: times)
        } else {
            out += selectorLine
        }
        out += "\n"

        let declTimes = times + 1
        for decl in step.declarations {
            out += decl.serialized.indent(indentation, times: declTimes)
            out += "\n"
        }

        let closing = "}"
        if times > 0 {
            out += closing.indent(indentation, times: times)
        } else {
            out += closing
        }
        out += "\n"

        return out
    }

    private func renderMedia(
        _ media: CSSMedia,
        options: CSSRenderOptions,
        cache: inout [CSSSelector: SelectorUsage]
    ) -> String {
        var inner = ""

        for rule in media.rules {
            let decision = decide(rule: rule, options: options, cache: &cache)
            switch decision {
            case .keep:
                inner += renderRule(rule, options: options, times: 1)

            case .commented:
                let rendered = renderRule(rule, options: options, times: 1)
                inner += "/* UNUSED RULE START */\n"
                inner += rendered
                inner += "/* UNUSED RULE END */\n\n"

            case .drop:
                break
            }
        }

        guard !inner.isEmpty else { return "" }

        var out = ""
        // a query that names its own at-rule (`@container way (max-width: 560px)`,
        // `@supports (…)`) is written as given; otherwise it is a media query
        out += (media.query.hasPrefix("@") ? media.query : "@media " + media.query) + " {\n"
        out += inner
        out += "}\n\n"
        return out
    }

    private enum RuleDecision {
        case keep
        case drop
        case commented
    }

    private enum SelectorUsage {
        case used
        case unused
        case unknown
    }

    private func decide(
        rule: CSSRule,
        options: CSSRenderOptions,
        cache: inout [CSSSelector: SelectorUsage]
    ) -> RuleDecision {
        guard
            (options.usedClassNames?.isEmpty == false) ||
            (options.usedIDs?.isEmpty == false)
        else {
            return .keep
        }

        guard options.unreferenced != .keep else {
            return .keep
        }

        let usage: SelectorUsage
        if let cached = cache[rule.selector] {
            usage = cached
        } else {
            let computed = isSelectorUsed(
                rule.selector,
                usedClasses: options.usedClassNames ?? [],
                usedIDs: options.usedIDs ?? []
            )
            cache[rule.selector] = computed
            usage = computed
        }

        switch usage {
        case .unknown, .used:
            return .keep
        case .unused:
            switch options.unreferenced {
            case .keep:      return .keep
            case .drop:      return .drop
            case .commented: return .commented
            }
        }
    }

    private func isSelectorUsed(
        _ selector:
            CSSSelector,
        usedClasses:
            Set<String>,
        usedIDs:
            Set<String>
    ) -> SelectorUsage {
        guard
            let groups =
                selector
                    .symbolGroups
        else {
            return .unknown
        }

        var anyUsed =
            false

        var anySimpleSeen =
            false

        var anyUnknown =
            false

        for group
            in groups
        {
            guard
                group
                    .isPureClassOrID
            else {
                anyUnknown =
                    true

                continue
            }

            anySimpleSeen =
                true

            let classUsed =
                group
                    .classes
                    .contains { value in
                        usedClasses
                            .contains(
                                value.rawValue
                            )
                    }

            let idUsed =
                group
                    .ids
                    .contains { value in
                        usedIDs
                            .contains(
                                value.rawValue
                            )
                    }

            if
                classUsed
                || idUsed
            {
                anyUsed =
                    true
            }
        }

        if anyUsed {
            return .used
        }

        if
            !anySimpleSeen
            || anyUnknown
        {
            return .unknown
        }

        return .unused
    }

}

extension Array where Element == [CSSStyleSheet] {
    public func merged() -> CSSStyleSheet {
        let flat = self.flatMap { $0 }
        return CSSStyleSheet.merged(flat)
    }
}

extension Array where Element == CSSStyleSheet {
    /// Merge an array of stylesheets into a single one, preserving order.
    public func merged() -> CSSStyleSheet {
        CSSStyleSheet.merged(self)
    }

    // /// Render an array of stylesheets as if they were a single sheet.
    // public func render(indentation: Int = 4) -> String {
    //     merged().render(indentation: indentation)
    // }

    public func render(options: CSSRenderOptions) -> String {
        merged().render(options: options)
    }
}

extension CSSStyleSheet {
    /// Returns all custom properties (`--foo`) from rules matching `selector`.
    ///
    /// - Parameters:
    ///   - selector: CSS selector to match rules on (defaults to `:root`).
    ///   - filter:   Optional filter on the resulting tokens.
    public func customProperties(
        selector: String = ":root",
        filter: ((CSSCustomProperty) -> Bool)? = nil
    ) -> [CSSCustomProperty] {
        _extractCustomCSSProperties(from: rules, selector: selector, filter: filter)
    }

    public func renderedStyleProfile(
        title: String,
        subtitle: String? = nil,
        selector: String = ":root",
        includeUngroupedGroup: Bool = true,
        ungroupedTitle: String = "Other tokens"
    ) -> RenderedStyleProfile {
        RenderedStyleProfile.fromStyleSheet(
            self,
            title: title,
            subtitle: subtitle,
            selector: selector,
            includeUngroupedGroup: includeUngroupedGroup,
            ungroupedTitle: ungroupedTitle
        )
    }
}

extension CSSStyleSheet {
    /// Returns a new stylesheet where rules with identical selectors
    /// are merged into a single rule, preserving selector order and
    /// declaration order. Media blocks are merged similarly.
    public func mergingDuplicateSelectors() -> CSSStyleSheet {
        let mergedTopLevel = mergeRules(self.rules)

        let mergedMedia = self.media.map { mediaBlock in
            CSSMedia(
                query: mediaBlock.query,
                rules: mergeRules(mediaBlock.rules)
            )
        }

        return CSSStyleSheet(
            rules: mergedTopLevel,
            media: mergedMedia,
            keyframes: self.keyframes
        )
    }

    @inline(__always)
    private func mergeRules(_ rules: [CSSRule]) -> [CSSRule] {
        var out: [CSSRule] = []
        out.reserveCapacity(rules.count)

        var indexBySelector: [CSSSelector: Int] = [:]
        indexBySelector.reserveCapacity(rules.count)

        for rule in rules {
            if let idx = indexBySelector[rule.selector] {
                out[idx].declarations.append(contentsOf: rule.declarations)
            } else {
                indexBySelector[rule.selector] = out.count
                out.append(rule)
            }
        }
        return out
    }
}

public extension CSSStyleSheet {
    func scoped<Scope: ScopeIdentifying>(
        _ scope: Scope
    ) -> CSSBundledSheet {
        CSSBundledSheet(
            scope: scope.scope,
            sheet: self
        )
    }

    func scoped(
        _ scope: ScopeIdentifier
    ) -> CSSBundledSheet {
        CSSBundledSheet(
            scope: scope,
            sheet: self
        )
    }
}
