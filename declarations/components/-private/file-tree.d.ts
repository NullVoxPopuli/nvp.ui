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
export declare const toInfo: (entry: FileTreeEntry) => FileTreeInfo;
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
/**
 * Turns paths such as `src/app.js` into folders and files.
 * In each folder, the folders come first, then the files, by name.
 */
export declare function buildTree(paths: readonly string[]): TreeNode[];
//# sourceMappingURL=file-tree.d.ts.map