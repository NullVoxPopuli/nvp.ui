import { ember, extensions } from "@embroider/vite";

import { babel } from "@rollup/plugin-babel";
import rehypeShiki from "@shikijs/rehype";
import { apiDocs, docs } from "kolay/vite";
import remarkFrontmatter from "remark-frontmatter";
import info from "unplugin-info/vite";
import { defineConfig } from "vite";

import { rehypeCodeToggle } from "./rehype-code-toggle.mjs";

const nm = `${process.cwd()}/node_modules`;

export default defineConfig({
  build: {
    sourceMap: true,
    target: ["esnext"],
  },
  resolve: {
    extensions,
    alias: {
      "nvp.ui/browser-window": `${process.cwd()}/src/components/browser-window.gts`,
      "nvp.ui/button": `${process.cwd()}/src/components/button.gts`,
      "nvp.ui/dialog": `${process.cwd()}/src/components/dialog.gts`,
      "nvp.ui/file-drop": `${process.cwd()}/src/components/file-drop.gts`,
      "nvp.ui/header": `${process.cwd()}/src/components/header.gts`,
      "nvp.ui/aberration": `${process.cwd()}/src/components/aberration.gts`,
      "nvp.ui/glitch": `${process.cwd()}/src/components/glitch.gts`,
      "nvp.ui/keys": `${process.cwd()}/src/components/keys.gts`,
      "nvp.ui/menu-button": `${process.cwd()}/src/components/menu-button.gts`,
      "nvp.ui/inline-confirm-button": `${process.cwd()}/src/components/inline-confirm-button.gts`,
      "nvp.ui/pagination": `${process.cwd()}/src/components/pagination.gts`,
      "nvp.ui/status-bar": `${process.cwd()}/src/components/status-bar.gts`,
      "nvp.ui/table": `${process.cwd()}/src/components/table.gts`,
      "nvp.ui/polite-sticky": `${process.cwd()}/src/components/polite-sticky.gts`,
      "nvp.ui/theme-toggle": `${process.cwd()}/src/components/theme-toggle.gts`,
      "nvp.ui/progress-circle": `${process.cwd()}/src/components/progress-circle.gts`,
      "nvp.ui/range-slider": `${process.cwd()}/src/components/range-slider.gts`,
      "nvp.ui/sparkles": `${process.cwd()}/src/components/sparkles.gts`,
      "nvp.ui/tabbed-shell-script": `${process.cwd()}/src/components/tabbed-shell-script.gts`,
      "nvp.ui/tabs": `${process.cwd()}/src/components/tabs.gts`,
      "nvp.ui/theme": `${process.cwd()}/src/components/theme.gts`,
      "nvp.ui/timeline": `${process.cwd()}/src/components/timeline.gts`,
      "nvp.ui/window": `${process.cwd()}/src/components/window.gts`,
      "nvp.ui/toast": `${process.cwd()}/src/components/toast.gts`,
      "nvp.ui": `${process.cwd()}/src/index.ts`,

      // All of this goes away when these addons are converted to V2
      // HOWEVER -- @ember/render-modifiers should be killed
      "ember-a11y-testing/test-support": `${nm}/ember-a11y-testing/addon-test-support`,
      "@ember/render-modifiers/modifiers/did-insert": `${nm}/@ember/render-modifiers/addon/modifiers/did-insert`,
      "@ember/render-modifiers/modifiers/did-update": `${nm}/@ember/render-modifiers/addon/modifiers/did-update`,
      "@ember/render-modifiers/modifiers/will-destroy": `${nm}/@ember/render-modifiers/addon/modifiers/will-destroy`,
      "ember-set-body-class/helpers/set-body-class": `${nm}/ember-set-body-class/addon/helpers/set-body-class`,
      "ember-on-resize-modifier/modifiers/on-resize": `${nm}/ember-on-resize-modifier/addon/modifiers/on-resize`,
    },
  },
  plugins: [
    ember(),
    babel({
      babelHelpers: "inline",
      extensions,
    }),
    info(),
    docs("Docs", {
      src: import.meta.resolve("../public/docs", import.meta.url),
      // DESIGN.md carries a machine-readable token map as YAML frontmatter
      remarkPlugins: [remarkFrontmatter],
      rehypePlugins: [
        rehypeCodeToggle,
        [
          rehypeShiki,
          {
            themes: {
              light: "github-light",
              dark: "github-dark",
            },
            defaultColor: "light-dark()",
          },
        ],
      ],
      scope: `
        import { ComponentSignature } from 'kolay';
      `,
    }),
    apiDocs(["."]),
  ],
  optimizeDeps: {
    // a wasm-providing dependency
    exclude: ["content-tag"],
    // for top-level-await, etc
    esbuildOptions: {
      target: "esnext",
    },
  },
});
