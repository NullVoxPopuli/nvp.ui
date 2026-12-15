/**
 * A file in `@files` of `FileTree`, when a plain path is not enough.
 */
export interface FileTreeInfo {
  /**
   * The path of the file. A `/` in it makes a folder.
   */
  path: string;

  /**
   * The file shows first, above the folders, with no rename and no delete.
   * For example, the entry file of a project.
   */
  pinned?: boolean;
}

export type FileTreeEntry = string | FileTreeInfo;

export const toInfo = (entry: FileTreeEntry): FileTreeInfo =>
  typeof entry === "string" ? { path: entry } : entry;

export interface FileNode {
  kind: "file";
  name: string;
  path: string;
}

export interface FolderNode {
  kind: "folder";
  name: string;
  path: string;
  children: TreeNode[];
}

export type TreeNode = FileNode | FolderNode;

function byName(a: TreeNode, b: TreeNode) {
  if (a.kind !== b.kind) return a.kind === "folder" ? -1 : 1;

  return a.name.localeCompare(b.name);
}

function sortLevel(nodes: TreeNode[]) {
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
function compactLevel(nodes: TreeNode[]) {
  for (let i = 0; i < nodes.length; i++) {
    let node = nodes[i] as TreeNode;

    if (node.kind !== "folder") continue;

    let only = node.children[0];

    while (node.children.length === 1 && only?.kind === "folder") {
      node = {
        kind: "folder",
        name: `${node.name}/${only.name}`,
        path: only.path,
        children: only.children,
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
export function buildTree(paths: readonly string[]): TreeNode[] {
  const root: TreeNode[] = [];
  const folders = new Map<string, FolderNode>();

  for (const path of paths) {
    const parts = path.split("/").filter(Boolean);
    let level = root;
    let folderPath = "";

    for (let i = 0; i < parts.length - 1; i++) {
      const name = parts[i] as string;

      folderPath = folderPath ? `${folderPath}/${name}` : name;

      let folder = folders.get(folderPath);

      if (!folder) {
        folder = { kind: "folder", name, path: folderPath, children: [] };
        folders.set(folderPath, folder);
        level.push(folder);
      }

      level = folder.children;
    }

    level.push({ kind: "file", name: parts[parts.length - 1] ?? path, path });
  }

  return sortLevel(compactLevel(root));
}
