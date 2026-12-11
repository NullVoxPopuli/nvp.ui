/**
 * A file in `@files` of `FileTree`, when a plain path is not enough.
 */

const toInfo = entry => typeof entry === "string" ? {
  path: entry
} : entry;
function byName(a, b) {
  if (a.kind !== b.kind) return a.kind === "folder" ? -1 : 1;
  return a.name.localeCompare(b.name);
}
function sortLevel(nodes) {
  nodes.sort(byName);
  for (const node of nodes) {
    if (node.kind === "folder") sortLevel(node.children);
  }
  return nodes;
}

/**
 * A folder with only one folder in it shows as one row, such as `src/lib`,
 * so a deep path does not push its files far to the right.
 */
function compactLevel(nodes) {
  for (let i = 0; i < nodes.length; i++) {
    let node = nodes[i];
    if (node.kind !== "folder") continue;
    let only = node.children[0];
    while (node.children.length === 1 && only?.kind === "folder") {
      node = {
        kind: "folder",
        name: `${node.name}/${only.name}`,
        path: only.path,
        children: only.children
      };
      only = node.children[0];
    }
    compactLevel(node.children);
    nodes[i] = node;
  }
  return nodes;
}

/**
 * Turns paths such as `src/app.js` into folders and files.
 * In each folder, the folders come first, then the files, by name.
 */
function buildTree(paths) {
  const root = [];
  const folders = new Map();
  for (const path of paths) {
    const parts = path.split("/").filter(Boolean);
    let level = root;
    let folderPath = "";
    for (let i = 0; i < parts.length - 1; i++) {
      const name = parts[i];
      folderPath = folderPath ? `${folderPath}/${name}` : name;
      let folder = folders.get(folderPath);
      if (!folder) {
        folder = {
          kind: "folder",
          name,
          path: folderPath,
          children: []
        };
        folders.set(folderPath, folder);
        level.push(folder);
      }
      level = folder.children;
    }
    level.push({
      kind: "file",
      name: parts[parts.length - 1] ?? path,
      path
    });
  }
  return sortLevel(compactLevel(root));
}

export { buildTree, toInfo };
//# sourceMappingURL=file-tree.js.map
