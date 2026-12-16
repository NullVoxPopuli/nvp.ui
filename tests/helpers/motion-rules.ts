/**
 * A test cannot turn on `prefers-reduced-motion: reduce`,
 * so these helpers read the loaded rules instead:
 * every rule that moves an element must be inside
 * `@media (prefers-reduced-motion: no-preference)`.
 */
const MOTION = [
  "animation",
  "transition",
  "transform",
  "translate",
  "scale",
  "rotate",
  "clip-path",
];

function matchesClass(rule: CSSStyleRule, className: string) {
  let current: CSSRule | null = rule;

  while (current) {
    if (current instanceof CSSStyleRule && current.selectorText.includes(className)) {
      return true;
    }

    current = current.parentRule;
  }

  return false;
}

export function insideNoPreference(rule: CSSRule) {
  let current = rule.parentRule;

  while (current) {
    if (
      current instanceof CSSMediaRule &&
      current.conditionText.includes("prefers-reduced-motion: no-preference")
    ) {
      return true;
    }

    current = current.parentRule;
  }

  return false;
}

function collectStyleRules(rules: CSSRuleList, into: CSSStyleRule[]) {
  for (const rule of rules) {
    if (rule instanceof CSSStyleRule) into.push(rule);
    if ("cssRules" in rule) collectStyleRules(rule.cssRules as CSSRuleList, into);
  }

  return into;
}

/**
 * The loaded style rules for `className` that set a motion property.
 */
export function motionRules(className: string) {
  const found: CSSStyleRule[] = [];

  for (const sheet of document.styleSheets) {
    for (const rule of collectStyleRules(sheet.cssRules, [])) {
      if (!matchesClass(rule, className)) continue;

      const moves = MOTION.some((property) => rule.style.getPropertyValue(property) !== "");

      if (moves) found.push(rule);
    }
  }

  return found;
}
