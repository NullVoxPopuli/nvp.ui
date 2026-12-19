import "./spinner.css"
import '../variables-goOgJf2v.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

function clamp(value) {
  return Math.min(100, Math.max(0, value));
}
function isKnown(value) {
  return typeof value === "number" && !Number.isNaN(value);
}
/**
 * `pathLength="100"` on the arc makes the dash length equal the percent.
 */
function dash(progress) {
  if (!isKnown(progress)) return "25 75";
  const filled = clamp(progress);
  return `${filled} ${100 - filled}`;
}
function valueNow(progress) {
  return isKnown(progress) ? Math.round(clamp(progress)) : undefined;
}
const Spinner = setComponentTemplate(precompileTemplate("{{!-- The svg is aria-hidden, so the progressbar has no semantic children. --}}\n{{!-- template-lint-disable require-presentational-children --}}\n<span class=\"nvp__spinner\" role=\"progressbar\" aria-label=\"Loading\" aria-valuemin={{if (isKnown @progress) \"0\"}} aria-valuemax={{if (isKnown @progress) \"100\"}} aria-valuenow={{valueNow @progress}} data-size={{if @size @size \"medium\"}} data-speed={{if @speed @speed \"normal\"}} data-indeterminate={{if (isKnown @progress) false true}} ...attributes>\n  <svg viewBox=\"0 0 24 24\" aria-hidden=\"true\">\n    <circle class=\"nvp__spinner__track\" cx=\"12\" cy=\"12\" r=\"10\" />\n    <circle class=\"nvp__spinner__arc\" cx=\"12\" cy=\"12\" r=\"10\" pathLength=\"100\" stroke-dasharray={{dash @progress}} />\n  </svg>\n</span>", {
  strictMode: true,
  scope: () => ({
    isKnown,
    valueNow,
    dash
  })
}), templateOnly());

export { Spinner };
//# sourceMappingURL=spinner.js.map
