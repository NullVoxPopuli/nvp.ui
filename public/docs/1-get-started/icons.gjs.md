# Icons

nvp.ui uses [Material Symbols](https://fonts.google.com/icons), from the [`@iconify-json/material-symbols`](https://www.npmjs.com/package/@iconify-json/material-symbols) package.
Use the same icons in your app, so that your icons look like the icons in the components.
To set up the icon imports, see [Set up](/Docs/1-get-started/intro#icons).
For the GitHub and Ember logos, see [Logos](/Docs/7-data-display/logos).

Each `~icons/material-symbols/*` import is a component:

```gjs
import Close from "~icons/material-symbols/close-outline";

<template>
  <button type="button" aria-label="Close">
    <Close aria-hidden="true" />
  </button>
</template>
```

Each icon is as big as the text and has the text color.
`aria-hidden="true"` hides the icon from screen readers. The button or the text next to the icon gives the meaning.
To change the size, set `width` and `height` in CSS. The `width` and `height` attributes do not work, because the icon sets its own.

## Which name

Material Symbols has outlined, rounded, and sharp versions of each icon.
nvp.ui uses the outlined version. Its name ends in `-outline`, such as `close-outline`.
The name with no ending is the filled version.
Use it for an icon that is mostly a solid shape at small sizes, such as `person` and `light-mode`.

Find more icons at [icones.js.org/collection/material-symbols](https://icones.js.org/collection/material-symbols).

## Recommendations

These are the icons that nvp.ui and this site use, and good matches for other common actions.
Each icon says when to use it. Where icons look alike, the group starts with the rule that tells them apart.
Click a name to copy the import path.

```gjs live no-shadow
import Add from "~icons/material-symbols/add-outline";
import AccountTree from "~icons/material-symbols/account-tree-outline";
import ArrowBack from "~icons/material-symbols/arrow-back-outline";
import ArrowDownward from "~icons/material-symbols/arrow-downward-outline";
import ArrowDropDown from "~icons/material-symbols/arrow-drop-down-outline";
import ArrowForward from "~icons/material-symbols/arrow-forward-outline";
import ArrowUpward from "~icons/material-symbols/arrow-upward-outline";
import Check from "~icons/material-symbols/check-outline";
import CheckCircle from "~icons/material-symbols/check-circle-outline";
import ChevronLeft from "~icons/material-symbols/chevron-left-outline";
import ChevronRight from "~icons/material-symbols/chevron-right-outline";
import Close from "~icons/material-symbols/close-outline";
import Code from "~icons/material-symbols/code-outline";
import CodeOff from "~icons/material-symbols/code-off-outline";
import ContentCopy from "~icons/material-symbols/content-copy-outline";
import CropSquare from "~icons/material-symbols/crop-square-outline";
import CropSquareSharp from "~icons/material-symbols/crop-square-outline-sharp";
import DarkMode from "~icons/material-symbols/dark-mode";
import Delete from "~icons/material-symbols/delete-outline";
import DeployedCode from "~icons/material-symbols/deployed-code-outline";
import Download from "~icons/material-symbols/download-outline";
import DragIndicator from "~icons/material-symbols/drag-indicator-outline";
import Edit from "~icons/material-symbols/edit-outline";
import ErrorIcon from "~icons/material-symbols/error-outline";
import Folder from "~icons/material-symbols/folder-outline";
import FolderOpen from "~icons/material-symbols/folder-open-outline";
import Fullscreen from "~icons/material-symbols/fullscreen-outline";
import FullscreenExit from "~icons/material-symbols/fullscreen-exit-outline";
import Info from "~icons/material-symbols/info-outline";
import KeyboardArrowDown from "~icons/material-symbols/keyboard-arrow-down-outline";
import KeyboardDoubleArrowLeft from "~icons/material-symbols/keyboard-double-arrow-left-outline";
import KeyboardDoubleArrowRight from "~icons/material-symbols/keyboard-double-arrow-right-outline";
import LightMode from "~icons/material-symbols/light-mode";
import Menu from "~icons/material-symbols/menu-outline";
import MoreVert from "~icons/material-symbols/more-vert-outline";
import NoteAdd from "~icons/material-symbols/note-add-outline";
import OpenInNew from "~icons/material-symbols/open-in-new-outline";
import Package2 from "~icons/material-symbols/package-2-outline";
import Pause from "~icons/material-symbols/pause-outline";
import Person from "~icons/material-symbols/person";
import PlayArrow from "~icons/material-symbols/play-arrow-outline";
import Redo from "~icons/material-symbols/redo-outline";
import Refresh from "~icons/material-symbols/refresh-outline";
import Remove from "~icons/material-symbols/remove-outline";
import Search from "~icons/material-symbols/search-outline";
import Settings from "~icons/material-symbols/settings-outline";
import Share from "~icons/material-symbols/share-outline";
import SkipNext from "~icons/material-symbols/skip-next-outline";
import Undo from "~icons/material-symbols/undo-outline";
import UnfoldMore from "~icons/material-symbols/unfold-more-outline";
import Upload from "~icons/material-symbols/upload-outline";
import ViewColumn from "~icons/material-symbols/view-column-outline";
import VolumeOff from "~icons/material-symbols/volume-off";
import VolumeUp from "~icons/material-symbols/volume-up";
import Warning from "~icons/material-symbols/warning-outline";
import WandStars from "~icons/material-symbols/wand-stars-outline";

<template>
  {{#each USES as |group|}}
    <h3 class="docs-icons__use">{{group.use}}</h3>
    {{#if group.rule}}
      <p class="docs-icons__rule">{{group.rule}}</p>
    {{/if}}
    <ul class="docs-icons">
      {{#each group.icons as |i|}}
        <li>
          <i.svg aria-hidden="true" />
          <button type="button" class="docs-icons__file" {{on "click" (fn copy i.file)}}>
            <code>{{i.file}}</code>
          </button>
          <p class="docs-icons__when">{{i.when}}</p>
        </li>
      {{/each}}
    </ul>
  {{/each}}
</template>

const icon = (svg, file, when) => ({ svg, file, when });

const copy = (file) => navigator.clipboard?.writeText(`~icons/material-symbols/${file}`);

const USES = [
  {
    use: "Close or dismiss",
    rule: "Close takes something off the screen. It does not delete data. To delete data, use delete.",
    icons: [
      icon(
        Close,
        "close-outline",
        "Close a dialog, toast, tab, or panel. Clear the text in a search field.",
      ),
    ],
  },
  {
    use: "Open and close",
    rule: "The shape tells the user where the content opens. A chevron opens content in place, and the content pushes the page down. A solid triangle opens a menu on top of the page.",
    icons: [
      icon(
        ChevronRight,
        "chevron-right-outline",
        "At the start of a row that has children, such as a folder in a tree. It turns to point down while the row is open.",
      ),
      icon(
        KeyboardArrowDown,
        "keyboard-arrow-down-outline",
        "At the end of a section header that expands in place, such as an accordion. It turns to point up while the section is open.",
      ),
      icon(
        ArrowDropDown,
        "arrow-drop-down-outline",
        "After the text of a button that opens a menu or a list of choices on top of the page. It turns to point up while the menu is open.",
      ),
    ],
  },
  {
    use: "Go back and forward",
    rule: "A chevron moves one step through a list of items of the same kind. An arrow with a tail goes to a different view.",
    icons: [
      icon(
        ChevronLeft,
        "chevron-left-outline",
        "The previous item: a page of results, a month in a calendar, a slide, or the browser history in BrowserWindow.",
      ),
      icon(
        ChevronRight,
        "chevron-right-outline",
        "The next item, in the same places as chevron_left.",
      ),
      icon(
        ArrowBack,
        "arrow-back-outline",
        "Leave this view and go up to the view that opened it, such as from a detail page to its list. Put it at the start of a header.",
      ),
      icon(
        ArrowForward,
        "arrow-forward-outline",
        "Go to the next view or step, with text, such as a Next or Continue button.",
      ),
    ],
  },
  {
    use: "Show and hide a side panel",
    rule: "The double chevron points to where the panel goes.",
    icons: [
      icon(
        KeyboardDoubleArrowLeft,
        "keyboard-double-arrow-left-outline",
        "Collapse a panel on the left side.",
      ),
      icon(
        KeyboardDoubleArrowRight,
        "keyboard-double-arrow-right-outline",
        "Expand a collapsed panel on the left side.",
      ),
      icon(
        ViewColumn,
        "view-column-outline",
        "Change the layout of the panes, such as from one pane to two side by side.",
      ),
    ],
  },
  {
    use: "More actions",
    icons: [
      icon(
        Menu,
        "menu-outline",
        "Open the main navigation of the app, usually on a narrow screen.",
      ),
      icon(
        MoreVert,
        "more-vert-outline",
        "Open a menu of more actions for one item, such as a row or a card.",
      ),
    ],
  },
  {
    use: "Add, edit, and delete",
    icons: [
      icon(Add, "add-outline", "Make a new item, such as a new tab or a new row."),
      icon(Edit, "edit-outline", "Change an item that exists, such as to rename it."),
      icon(
        Delete,
        "delete-outline",
        "Remove data for good. Ask the user to confirm, for example with InlineConfirmButton.",
      ),
      icon(NoteAdd, "note-add-outline", "Make a new file or document."),
    ],
  },
  {
    use: "Selected or done",
    icons: [
      icon(
        Check,
        "check-outline",
        "Next to the selected choice in a menu, or next to text that says a step passed.",
      ),
      icon(
        CheckCircle,
        "check-circle-outline",
        "A success message, or a finished step, with no other text near it.",
      ),
    ],
  },
  {
    use: "Sort a column",
    rule: "Show one icon at a time in the column header.",
    icons: [
      icon(UnfoldMore, "unfold-more-outline", "The column can sort, but it is not sorted now."),
      icon(ArrowUpward, "arrow-upward-outline", "The column sorts from low to high."),
      icon(ArrowDownward, "arrow-downward-outline", "The column sorts from high to low."),
    ],
  },
  {
    use: "Undo and redo",
    icons: [
      icon(Undo, "undo-outline", "Reverse the last change."),
      icon(Redo, "redo-outline", "Do again the change that undo reversed."),
    ],
  },
  {
    use: "Search",
    icons: [
      icon(Search, "search-outline", "A button that opens search, or the start of a search field."),
    ],
  },
  {
    use: "Links that leave the app",
    icons: [
      icon(
        OpenInNew,
        "open-in-new-outline",
        "After the text of a link that opens a new tab or a different site.",
      ),
    ],
  },
  {
    use: "Copy, share, download, and upload",
    icons: [
      icon(
        ContentCopy,
        "content-copy-outline",
        "Copy text to the clipboard. Show check for a moment after the copy.",
      ),
      icon(Share, "share-outline", "Send a link to a different person or app."),
      icon(Download, "download-outline", "Save a file on the device."),
      icon(Upload, "upload-outline", "Choose files on the device and add them."),
    ],
  },
  {
    use: "Files and folders",
    icons: [
      icon(Folder, "folder-outline", "A folder that is closed."),
      icon(
        FolderOpen,
        "folder-open-outline",
        "A folder that is open, or an action that opens a project.",
      ),
      icon(
        AccountTree,
        "account-tree-outline",
        "Show the structure of the files, such as a button that shows a file tree.",
      ),
    ],
  },
  {
    use: "Packages and dependencies",
    icons: [
      icon(Package2, "package-2-outline", "A package from a registry, such as npm."),
      icon(DeployedCode, "deployed-code-outline", "A module, or a build that is ready to deploy."),
    ],
  },
  {
    use: "Code",
    rule: "Show the icon for what a click does, not for what is on the screen now.",
    icons: [
      icon(Code, "code-outline", "Show the source code."),
      icon(CodeOff, "code-off-outline", "Hide the source code."),
    ],
  },
  {
    use: "Media",
    icons: [
      icon(PlayArrow, "play-arrow-outline", "Start the media."),
      icon(Pause, "pause-outline", "Stop the media, and keep the position."),
      icon(SkipNext, "skip-next-outline", "Go to the next track or step."),
      icon(VolumeUp, "volume-up", "The sound is on. A click mutes it."),
      icon(VolumeOff, "volume-off", "The sound is muted. A click turns it on."),
    ],
  },
  {
    use: "Window controls",
    icons: [
      icon(Remove, "remove-outline", "Minimize a window."),
      icon(
        CropSquare,
        "crop-square-outline",
        "Maximize a window, in a title bar with round corners.",
      ),
      icon(
        CropSquareSharp,
        "crop-square-outline-sharp",
        "Maximize a window, in a Windows-style title bar with square corners.",
      ),
      icon(
        Fullscreen,
        "fullscreen-outline",
        "Fill the whole screen. Maximize fills only the area of the app.",
      ),
      icon(FullscreenExit, "fullscreen-exit-outline", "Leave full screen."),
      icon(Refresh, "refresh-outline", "Load the content again."),
    ],
  },
  {
    use: "Light and dark theme",
    icons: [
      icon(LightMode, "light-mode", "The light theme."),
      icon(DarkMode, "dark-mode", "The dark theme."),
    ],
  },
  {
    use: "Status",
    icons: [
      icon(Info, "info-outline", "Information that needs no action."),
      icon(Warning, "warning-outline", "Something can go wrong, but the user can continue."),
      icon(ErrorIcon, "error-outline", "Something failed, and the user must do something."),
    ],
  },
  {
    use: "Other",
    icons: [
      icon(Person, "person", "A user, or an avatar with no picture."),
      icon(Settings, "settings-outline", "Open the settings."),
      icon(
        DragIndicator,
        "drag-indicator-outline",
        "A handle to drag an item to a different position.",
      ),
      icon(
        WandStars,
        "wand-stars-outline",
        "An automatic change, such as to format code or to fix a problem.",
      ),
    ],
  },
];
```

## Motion

Some icons in nvp.ui components move to show a change of state:

- `arrow-drop-down` in Menu and MenuButton points up while the menu is open.
- `chevron-right` in FileTree turns down while the folder is open.
- `light-mode` and `dark-mode` in ThemeToggle turn in when the ball moves away.
- `open-in-new` in ExternalLink moves toward its corner on hover and focus.

If the user asks for reduced motion (`prefers-reduced-motion`), the icons change with no motion.

## Brand icons

Material Symbols has no brand logos, such as GitHub.
nvp.ui has the GitHub and Ember logos as components. See [Logos](/Docs/7-data-display/logos).
For other brands, use the SVG file from the brand. unplugin-icons can load a folder of your own SVG files as a [custom collection](https://github.com/unplugin/unplugin-icons#custom-icons).

## Credit

Material Symbols are by Google, under the [Apache License 2.0](https://www.apache.org/licenses/LICENSE-2.0).
The Sparkles star is drawn for nvp.ui, under the nvp.ui MIT license.
The GitHub mark is from Octicons, under the MIT license. The Ember logo is a trademark of Tilde Inc.
