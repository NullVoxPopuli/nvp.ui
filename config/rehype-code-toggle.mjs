/**
 * Wraps the source snippet of each live demo in a `<details>`,
 * so a reader can expand the code for one demo.
 * The `?code=1` query param shows all of them at once (see docs.css).
 *
 * Snippets that are not next to a demo (plain code fences) stay as they are.
 */
export function rehypeCodeToggle() {
  return (tree) => wrapIn(tree);
}

function wrapIn(parent) {
  if (!Array.isArray(parent.children)) return;

  const children = parent.children;

  for (let i = 0; i < children.length; i++) {
    const child = children[i];

    if (isSnippet(child) && isDemo(previousNode(children, i))) {
      children[i] = {
        type: "element",
        tagName: "details",
        properties: { className: ["docs-code"] },
        children: [
          {
            type: "element",
            tagName: "summary",
            properties: {},
            children: [{ type: "text", value: "Code" }],
          },
          child,
        ],
      };

      continue;
    }

    wrapIn(child);
  }
}

function previousNode(children, index) {
  for (let i = index - 1; i >= 0; i--) {
    const node = children[i];

    if (node.type === "text" && node.value.trim() === "") continue;

    return node;
  }

  return undefined;
}

function hasClass(node, name) {
  return node?.type === "element" && (node.properties?.className ?? []).includes(name);
}

function isSnippet(node) {
  return hasClass(node, "repl-sdk__snippet");
}

/**
 * repl-sdk emits the demo placeholder as a raw HTML string, not an element.
 */
function isDemo(node) {
  return node?.type === "raw" && node.value.includes('class="repl-sdk__demo"');
}
