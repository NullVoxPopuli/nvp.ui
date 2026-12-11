import "./theme-toggle.css"
import '../variables-goOgJf2v.js';
import '../focus-C7z7jBjO.js';
import '../sr-only-g5BBISFg.js';
import '../button-BPgeLyPB.js';
import DarkModeSvg from '@material-symbols/svg-600/outlined/dark_mode-fill.svg';
import LightModeSvg from '@material-symbols/svg-600/outlined/light_mode-fill.svg';
import { colorScheme } from 'ember-primitives/color-scheme';
import { Switch } from 'ember-primitives/components/switch';
import { Icon } from './-private/icon.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

function toggleTheme() {
  if (colorScheme.current === "dark") {
    colorScheme.update("light");
  } else {
    colorScheme.update("dark");
  }
}
function isDark() {
  return colorScheme.current === "dark";
}
const ThemeToggle = setComponentTemplate(precompileTemplate("<Switch class=\"nvp__site-theme-toggle\" ...attributes as |s|>\n  <s.Control name=\"color-scheme\" checked={{(isDark)}} {{on \"change\" toggleTheme}} />\n  <s.Label>\n    <span class=\"nvp__sr-only\">Toggle between light and dark mode</span>\n    {{!--\n      \uD83C\uDFB5 It's raining, it's pouring, ... \uD83C\uDFB5\n      https://www.youtube.com/watch?v=ll5ykbAumD4\n    --}}\n    <Icon @svg={{DarkModeSvg}} class=\"nvp__site-theme-toggle__moon\" />\n    <Icon @svg={{LightModeSvg}} class=\"nvp__site-theme-toggle__sun\" />\n    <span class=\"ball nvp__button\"></span>\n  </s.Label>\n</Switch>", {
  strictMode: true,
  scope: () => ({
    Switch,
    isDark,
    toggleTheme,
    Icon,
    DarkModeSvg,
    LightModeSvg
  })
}), templateOnly());

export { ThemeToggle };
//# sourceMappingURL=theme-toggle.js.map
