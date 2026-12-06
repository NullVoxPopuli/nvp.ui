import "./variables.css";
import "./focus.css";
import "./file-tree.css";

import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { uniqueId } from "@ember/helper";
import { trackedSet } from "@ember/reactive/collections";
import { htmlSafe } from "@ember/template";

import { modifier } from "ember-modifier";

import { buildTree } from "./-private/file-tree.ts";
import { InlineConfirmButton } from "./inline-confirm-button.gts";

import type { TreeNode } from "./-private/file-tree.ts";
import type { TOC } from "@ember/component/template-only";

export interface Signature {
  /**
   * The `<nav>` around the tree.
   */
  Element: HTMLElement;
  Args: {
    /**
     * The paths of the files. A `/` in a path makes a folder:
     * `src/app.js` shows the file `app.js` in the folder `src`.
     */
    files: readonly string[];

    /**
     * The accessible name of the tree, and the text above it.
     * Default: "Files".
     */
    label?: string;

    /**
     * The path of the open file. It shows as the current file.
     */
    current?: string;

    /**
     * Paths from `@files` that show first, above the folders,
     * with no rename and no delete. For example, the entry file of a project.
     */
    fixed?: readonly string[];

    /**
     * Called with the path of the file that the user clicked.
     */
    onOpen?: (path: string) => void;

    /**
     * Shows the "New file" button.
     *
     * Called with the name that the user typed.
     * Return a problem, such as "That name is taken", to keep the name field open
     * and show the problem. Return nothing when the file was added.
     */
    onAdd?: (path: string) => string | undefined;

    /**
     * Shows a rename button on each file. A double click on a file also renames it.
     *
     * Return a problem to keep the name field open and show the problem.
     */
    onRename?: (from: string, to: string) => string | undefined;

    /**
     * Shows a delete button on each file. The user confirms first.
     */
    onRemove?: (path: string) => unknown;

    /**
     * Shows the "Import files" button, and takes files dropped on the tree.
     *
     * Return a problem, such as "app.js is already in the project", to show it.
     */
    onImport?: (files: File[]) => string | undefined | Promise<string | undefined>;

    /**
     * The text in the name field when the user adds a file.
     * Default: an empty field.
     */
    newFileName?: string;
  };
  Blocks: {
    /**
     * Shows after the name of each file, for example a tag such as "entry".
     */
    badge: [path: string];

    /**
     * Shows below the tree, for example a hint about how to add files.
     */
    footer: [];
  };
}

const focusAndSelectName = modifier((input: HTMLInputElement) => {
  input.focus();

  const dot = input.value.lastIndexOf(".");
  const slash = input.value.lastIndexOf("/") + 1;

  input.setSelectionRange(slash, dot > slash ? dot : input.value.length);
});

interface NameFormSignature {
  Args: {
    label: string;
    initial?: string;
    save: (name: string) => string | undefined;
    cancel: () => void;
  };
}

class NameForm extends Component<NameFormSignature> {
  @tracked problem: string | undefined;

  handleSubmit = (event: SubmitEvent) => {
    event.preventDefault();

    const name = new FormData(event.currentTarget as HTMLFormElement).get("name");

    this.problem = this.args.save(typeof name === "string" ? name.trim() : "");
  };

  handleKey = (event: KeyboardEvent) => {
    if (event.key !== "Escape") return;

    event.stopPropagation();
    this.args.cancel();
  };

  <template>
    {{#let (uniqueId) as |problemId|}}
      <form class="nvp__file-tree__form" {{on "submit" this.handleSubmit}}>
        <input
          name="name"
          aria-label={{@label}}
          aria-invalid={{if this.problem "true"}}
          aria-describedby={{if this.problem problemId}}
          value={{@initial}}
          autocomplete="off"
          spellcheck="false"
          {{focusAndSelectName}}
          {{on "keydown" this.handleKey}}
          {{on "blur" @cancel}}
        />
        {{#if this.problem}}
          <p id={{problemId}} class="nvp__file-tree__problem" role="alert">{{this.problem}}</p>
        {{/if}}
      </form>
    {{/let}}
  </template>
}

/**
 * Material Design Icons, Apache License 2.0.
 */
const AddIcon = <template>
  <svg viewBox="0 0 24 24" width="1em" height="1em" aria-hidden="true"><path
      fill="currentColor"
      d="M13.81 22H6c-1.11 0-2-.89-2-2V4a2 2 0 0 1 2-2h8l6 6v5.09c-.33-.05-.66-.09-1-.09s-.67.04-1 .09V9h-5V4H6v16h7.09c.12.72.37 1.39.72 2M23 18h-3v-3h-2v3h-3v2h3v3h2v-3h3z"
    /></svg>
</template>;

const ImportIcon = <template>
  <svg viewBox="0 0 24 24" width="1em" height="1em" aria-hidden="true"><path
      fill="currentColor"
      d="M2 12h2v5h16v-5h2v5c0 1.11-.89 2-2 2H4a2 2 0 0 1-2-2zM12 2L6.46 7.46l1.42 1.42L11 5.75V15h2V5.75l3.13 3.13l1.42-1.43z"
    /></svg>
</template>;

const RenameIcon = <template>
  <svg viewBox="0 0 24 24" width="1em" height="1em" aria-hidden="true"><path
      fill="currentColor"
      d="m14.06 9l.94.94L5.92 19H5v-.92zm3.6-6c-.25 0-.51.1-.7.29l-1.83 1.83l3.75 3.75l1.83-1.83c.39-.39.39-1.04 0-1.41l-2.34-2.34c-.2-.2-.45-.29-.71-.29m-3.6 3.19L3 17.25V21h3.75L17.81 9.94z"
    /></svg>
</template>;

const RemoveIcon = <template>
  <svg viewBox="0 0 24 24" width="1em" height="1em" aria-hidden="true"><path
      fill="currentColor"
      d="M19 6.41L17.59 5L12 10.59L6.41 5L5 6.41L10.59 12L5 17.59L6.41 19L12 13.41L17.59 19L19 17.59L13.41 12z"
    /></svg>
</template>;

const ChevronIcon = <template>
  <svg viewBox="0 0 24 24" width="1em" height="1em" aria-hidden="true"><path
      fill="currentColor"
      d="M8.59 16.58L13.17 12L8.59 7.41L10 6l6 6l-6 6z"
    /></svg>
</template>;

const depthStyle = (depth: number) => htmlSafe(`--file-tree-depth: ${depth}`);

const next = (depth: number) => depth + 1;

interface FileRowSignature {
  Args: {
    tree: FileTree;
    path: string;
    name: string;
    depth: number;
    fixed?: boolean;
  };
  Blocks: {
    badge: [path: string];
  };
}

const FileRow: TOC<FileRowSignature> = <template>
  <li class="nvp__file-tree__item" style={{depthStyle @depth}}>
    {{#if (@tree.isRenaming @path)}}
      <NameForm
        @label="New name for {{@path}}"
        @initial={{@path}}
        @save={{@tree.renameTo}}
        @cancel={{@tree.stopRenaming}}
      />
    {{else}}
      <button
        type="button"
        class="nvp__file-tree__file"
        aria-current={{if (@tree.isCurrent @path) "true"}}
        data-path={{@path}}
        {{on "click" (fn @tree.open @path)}}
        {{on "dblclick" (fn @tree.startRenaming @path @fixed)}}
      >
        <span class="nvp__file-tree__name">{{@name}}</span>
        {{yield @path to="badge"}}
      </button>

      {{#unless @fixed}}
        {{#if @tree.args.onRename}}
          <button
            type="button"
            class="nvp__file-tree__action"
            aria-label="Rename {{@path}}"
            title="Rename {{@path}}"
            {{on "click" (fn @tree.startRenaming @path false)}}
          ><RenameIcon /></button>
        {{/if}}
        {{#if @tree.args.onRemove}}
          <InlineConfirmButton
            @label="Delete {{@path}}"
            @confirmLabel="Delete"
            @variant="bare"
            @onConfirm={{fn @tree.remove @path}}
            class="nvp__file-tree__action"
            title="Delete {{@path}}"
          ><RemoveIcon /></InlineConfirmButton>
        {{/if}}
      {{/unless}}
    {{/if}}
  </li>
</template>;

interface LevelSignature {
  Args: {
    tree: FileTree;
    nodes: TreeNode[];
    depth: number;
  };
  Blocks: {
    badge: [path: string];
  };
}

/**
 * One folder level. A folder renders the next level inside it.
 */
const Level: TOC<LevelSignature> = <template>
  {{#each @nodes as |node|}}
    {{#if (eq node.kind "folder")}}
      <li class="nvp__file-tree__item nvp__file-tree__folder-item" style={{depthStyle @depth}}>
        <button
          type="button"
          class="nvp__file-tree__folder"
          aria-expanded={{if (@tree.isCollapsed node.path) "false" "true"}}
          data-path={{node.path}}
          {{on "click" (fn @tree.toggle node.path)}}
        >
          <span class="nvp__file-tree__chevron"><ChevronIcon /></span>
          <span class="nvp__file-tree__name">{{node.name}}</span>
        </button>
      </li>
      {{#unless (@tree.isCollapsed node.path)}}
        <Level @tree={{@tree}} @nodes={{node.children}} @depth={{next @depth}}>
          <:badge as |path|>{{yield path to="badge"}}</:badge>
        </Level>
      {{/unless}}
    {{else}}
      <FileRow @tree={{@tree}} @path={{node.path}} @name={{node.name}} @depth={{@depth}}>
        <:badge as |path|>{{yield path to="badge"}}</:badge>
      </FileRow>
    {{/if}}
  {{/each}}
</template>;

/**
 * A list of the files of a project, with folders.
 * Each `@on…` argument adds the action that goes with it.
 */
export class FileTree extends Component<Signature> {
  @tracked isAdding = false;
  @tracked renaming: string | undefined;
  @tracked importProblem: string | undefined;
  @tracked isDropTarget = false;

  collapsed = trackedSet<string>();

  get label() {
    return this.args.label ?? "Files";
  }

  get fixed() {
    const fixed = new Set(this.args.fixed ?? []);

    return this.args.files.filter((path) => fixed.has(path));
  }

  get tree() {
    const fixed = new Set(this.args.fixed ?? []);

    return buildTree(this.args.files.filter((path) => !fixed.has(path)));
  }

  isCurrent = (path: string) => this.args.current === path;

  isRenaming = (path: string) => this.renaming === path;

  isCollapsed = (path: string) => this.collapsed.has(path);

  toggle = (path: string) => {
    if (this.collapsed.has(path)) {
      this.collapsed.delete(path);
    } else {
      this.collapsed.add(path);
    }
  };

  open = (path: string) => {
    this.args.onOpen?.(path);
  };

  startAdding = () => {
    this.renaming = undefined;
    this.isAdding = true;
  };

  /**
   * The name field fires blur when it leaves the page after a save,
   * so this does not write when the field is already closed.
   */
  stopAdding = () => {
    if (this.isAdding) this.isAdding = false;
  };

  add = (name: string) => {
    const problem = this.args.onAdd?.(name);

    if (!problem) this.isAdding = false;

    return problem;
  };

  startRenaming = (path: string, fixed?: boolean) => {
    if (fixed || !this.args.onRename) return;

    this.isAdding = false;
    this.renaming = path;
  };

  stopRenaming = () => {
    if (this.renaming !== undefined) this.renaming = undefined;
  };

  renameTo = (to: string) => {
    const from = this.renaming;

    if (from === undefined) return;

    if (to === from) {
      this.renaming = undefined;

      return;
    }

    const problem = this.args.onRename?.(from, to);

    if (!problem) this.renaming = undefined;

    return problem;
  };

  remove = (path: string) => this.args.onRemove?.(path);

  importFiles = async (files: File[]) => {
    if (!this.args.onImport || files.length === 0) return;

    this.importProblem = (await this.args.onImport(files)) || undefined;
  };

  handleImport = async (event: Event) => {
    const input = event.currentTarget as HTMLInputElement;

    await this.importFiles(Array.from(input.files ?? []));
    input.value = "";
  };

  handleDragOver = (event: DragEvent) => {
    if (!this.args.onImport) return;
    if (!event.dataTransfer?.types.includes("Files")) return;

    event.preventDefault();
    this.isDropTarget = true;
  };

  handleDragLeave = (event: DragEvent) => {
    const nav = event.currentTarget as HTMLElement;

    if (nav.contains(event.relatedTarget as Node | null)) return;

    this.isDropTarget = false;
  };

  handleDrop = async (event: DragEvent) => {
    if (!this.args.onImport) return;

    event.preventDefault();
    this.isDropTarget = false;
    await this.importFiles(Array.from(event.dataTransfer?.files ?? []));
  };

  <template>
    <nav
      class="nvp__file-tree"
      aria-label={{this.label}}
      data-drop-target={{if this.isDropTarget "true"}}
      {{on "dragover" this.handleDragOver}}
      {{on "dragleave" this.handleDragLeave}}
      {{on "drop" this.handleDrop}}
      ...attributes
    >
      <header class="nvp__file-tree__header">
        <span class="nvp__file-tree__label">{{this.label}}</span>
        <span class="nvp__file-tree__actions">
          {{#if @onAdd}}
            <button
              type="button"
              class="nvp__file-tree__action"
              aria-label="New file"
              title="New file"
              data-file-tree-add
              {{on "click" this.startAdding}}
            ><AddIcon /></button>
          {{/if}}
          {{#if @onImport}}
            <label class="nvp__file-tree__action" title="Import files">
              <ImportIcon />
              <span class="nvp__file-tree__hidden">Import files</span>
              <input
                type="file"
                multiple
                class="nvp__file-tree__hidden"
                data-file-tree-import
                {{on "change" this.handleImport}}
              />
            </label>
          {{/if}}
        </span>
      </header>

      <ul class="nvp__file-tree__list">
        {{#each this.fixed as |path|}}
          <FileRow @tree={{this}} @path={{path}} @name={{path}} @depth={{0}} @fixed={{true}}>
            <:badge as |p|>{{yield p to="badge"}}</:badge>
          </FileRow>
        {{/each}}

        <Level @tree={{this}} @nodes={{this.tree}} @depth={{0}}>
          <:badge as |p|>{{yield p to="badge"}}</:badge>
        </Level>

        {{#if this.isAdding}}
          <li class="nvp__file-tree__item" style={{depthStyle 0}}>
            <NameForm
              @label="New file name"
              @initial={{@newFileName}}
              @save={{this.add}}
              @cancel={{this.stopAdding}}
            />
          </li>
        {{/if}}
      </ul>

      {{#if this.importProblem}}
        <p class="nvp__file-tree__problem" role="alert">{{this.importProblem}}</p>
      {{/if}}

      {{#if (has-block "footer")}}
        <footer class="nvp__file-tree__footer">{{yield to="footer"}}</footer>
      {{/if}}
    </nav>
  </template>
}
