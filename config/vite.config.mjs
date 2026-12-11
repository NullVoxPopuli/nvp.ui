import { ember, extensions } from "@embroider/vite";

import { babel } from "@rollup/plugin-babel";
import rehypeShiki from "@shikijs/rehype";
import { apiDocs, docs } from "kolay/vite";
import remarkFrontmatter from "remark-frontmatter";
import info from "unplugin-info/vite";
import { defineConfig } from "vite";
import icons from "unplugin-icons/vite";

import { rehypeCodeToggle } from "./rehype-code-toggle.mjs";

const nm = `${process.cwd()}/node_modules`;

export default defineConfig({
  build: {
    sourceMap: true,
    target: ["esnext"],
  },
  resolve: {
    extensions,
    alias: [
      /**
       * Each `nvp.ui/<name>` subpath maps to its component module:
       * `<name>.gts`, or `<name>.ts` for a component in a folder.
       * The extensions above find the file.
       */
      {
        find: /^nvp\.ui\/([\w-]+)$/,
        replacement: `${process.cwd()}/src/components/$1`,
      },
      { find: "nvp.ui", replacement: `${process.cwd()}/src/index.ts` },

      // All of this goes away when these addons are converted to V2
      // HOWEVER -- @ember/render-modifiers should be killed
      {
        find: "ember-a11y-testing/test-support",
        replacement: `${nm}/ember-a11y-testing/addon-test-support`,
      },
      {
        find: "@ember/render-modifiers/modifiers/did-insert",
        replacement: `${nm}/@ember/render-modifiers/addon/modifiers/did-insert`,
      },
      {
        find: "@ember/render-modifiers/modifiers/did-update",
        replacement: `${nm}/@ember/render-modifiers/addon/modifiers/did-update`,
      },
      {
        find: "@ember/render-modifiers/modifiers/will-destroy",
        replacement: `${nm}/@ember/render-modifiers/addon/modifiers/will-destroy`,
      },
      {
        find: "ember-set-body-class/helpers/set-body-class",
        replacement: `${nm}/ember-set-body-class/addon/helpers/set-body-class`,
      },
      {
        find: "ember-on-resize-modifier/modifiers/on-resize",
        replacement: `${nm}/ember-on-resize-modifier/addon/modifiers/on-resize`,
      },
    ],
  },
  plugins: [
    ember(),
    icons({
      scale: 1,
      /**
       * The built-in "ember" compiler calls the runtime template compiler, because
       * Babel skips its extensionless modules. A `.gjs` module is compiled at build time.
       */
      compiler: {
        extension: "gjs",
        compiler: (svg) =>
          `export default <template>${svg.replace("<svg", "<svg ...attributes")}</template>;`,
      },
    }),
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
