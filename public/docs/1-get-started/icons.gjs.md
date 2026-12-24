# Icons

nvp.ui uses [Material Symbols](https://fonts.google.com/icons), from the [`@material-symbols/svg-600`](https://www.npmjs.com/package/@material-symbols/svg-600) package. If you use the same set in your app, your icons will match the ones in the components.

Importing `.svg` files needs a little bit of [set up](/Docs/1-get-started/intro#icons). The GitHub and Ember logos are over in [Logos](/Docs/8-data-display/logos).

```bash
pnpm add @material-symbols/svg-600
```

Each `.svg` import is a component:

```gjs
import Close from "@material-symbols/svg-600/outlined/close.svg";

<template>
  <button type="button" aria-label="Close">
    <Close width="1em" height="1em" fill="currentColor" aria-hidden="true" />
  </button>
</template>
```

The files don't have a size or a color of their own, so each icon needs these attributes:

- `width="1em" height="1em"` makes the icon the same size as the text
- `fill="currentColor"` makes the icon the same color as the text
- `aria-hidden="true"` hides the icon from screen readers, because the button or text next to the icon is what provides the meaning

## Which file

Each icon comes in three styles: `outlined`, `rounded`, and `sharp`. nvp.ui uses `outlined`.

Names ending in `-fill` are the filled version of the icon, which works better for icons that are mostly a solid shape at small sizes, like `person-fill` and `light_mode-fill`.

The weight is 600 because these icons are drawn at 48px, where 600 has the same stroke width as 400 does at 24px, so the icons stay readable at text size.

You can find more at [fonts.google.com/icons](https://fonts.google.com/icons) -- the file name is the icon name.

## Recommendations

These are the icons that nvp.ui and this site use, plus some good matches for other common actions. Where icons look alike, the group starts with how to tell them apart.

Click a file name to copy it.

```gjs live no-shadow
import Add from "@material-symbols/svg-600/outlined/add.svg";
import AccountTree from "@material-symbols/svg-600/outlined/account_tree.svg";
import ArrowBack from "@material-symbols/svg-600/outlined/arrow_back.svg";
import ArrowDownward from "@material-symbols/svg-600/outlined/arrow_downward.svg";
import ArrowDropDown from "@material-symbols/svg-600/outlined/arrow_drop_down.svg";
import ArrowForward from "@material-symbols/svg-600/outlined/arrow_forward.svg";
import ArrowUpward from "@material-symbols/svg-600/outlined/arrow_upward.svg";
import Check from "@material-symbols/svg-600/outlined/check.svg";
import CheckCircle from "@material-symbols/svg-600/outlined/check_circle.svg";
import ChevronLeft from "@material-symbols/svg-600/outlined/chevron_left.svg";
import ChevronRight from "@material-symbols/svg-600/outlined/chevron_right.svg";
import Close from "@material-symbols/svg-600/outlined/close.svg";
import Code from "@material-symbols/svg-600/outlined/code.svg";
import CodeOff from "@material-symbols/svg-600/outlined/code_off.svg";
import ContentCopy from "@material-symbols/svg-600/outlined/content_copy.svg";
import CropSquare from "@material-symbols/svg-600/outlined/crop_square.svg";
import CropSquareSharp from "@material-symbols/svg-600/sharp/crop_square.svg";
import DarkMode from "@material-symbols/svg-600/outlined/dark_mode-fill.svg";
import Delete from "@material-symbols/svg-600/outlined/delete.svg";
import DeployedCode from "@material-symbols/svg-600/outlined/deployed_code.svg";
import Download from "@material-symbols/svg-600/outlined/download.svg";
import DragIndicator from "@material-symbols/svg-600/outlined/drag_indicator.svg";
import Edit from "@material-symbols/svg-600/outlined/edit.svg";
import ErrorIcon from "@material-symbols/svg-600/outlined/error.svg";
import Folder from "@material-symbols/svg-600/outlined/folder.svg";
import FolderOpen from "@material-symbols/svg-600/outlined/folder_open.svg";
import Fullscreen from "@material-symbols/svg-600/outlined/fullscreen.svg";
import FullscreenExit from "@material-symbols/svg-600/outlined/fullscreen_exit.svg";
import Info from "@material-symbols/svg-600/outlined/info.svg";
import KeyboardArrowDown from "@material-symbols/svg-600/outlined/keyboard_arrow_down.svg";
import KeyboardDoubleArrowLeft from "@material-symbols/svg-600/outlined/keyboard_double_arrow_left.svg";
import KeyboardDoubleArrowRight from "@material-symbols/svg-600/outlined/keyboard_double_arrow_right.svg";
import LightMode from "@material-symbols/svg-600/outlined/light_mode-fill.svg";
import Menu from "@material-symbols/svg-600/outlined/menu.svg";
import MoreVert from "@material-symbols/svg-600/outlined/more_vert.svg";
import NoteAdd from "@material-symbols/svg-600/outlined/note_add.svg";
import OpenInNew from "@material-symbols/svg-600/outlined/open_in_new.svg";
import Package2 from "@material-symbols/svg-600/outlined/package_2.svg";
import Pause from "@material-symbols/svg-600/outlined/pause.svg";
import Person from "@material-symbols/svg-600/outlined/person-fill.svg";
import PlayArrow from "@material-symbols/svg-600/outlined/play_arrow.svg";
import Redo from "@material-symbols/svg-600/outlined/redo.svg";
import Refresh from "@material-symbols/svg-600/outlined/refresh.svg";
import Remove from "@material-symbols/svg-600/outlined/remove.svg";
import Search from "@material-symbols/svg-600/outlined/search.svg";
import Settings from "@material-symbols/svg-600/outlined/settings.svg";
import Share from "@material-symbols/svg-600/outlined/share.svg";
import SkipNext from "@material-symbols/svg-600/outlined/skip_next.svg";
import Undo from "@material-symbols/svg-600/outlined/undo.svg";
import UnfoldMore from "@material-symbols/svg-600/outlined/unfold_more.svg";
import Upload from "@material-symbols/svg-600/outlined/upload.svg";
import ViewColumn from "@material-symbols/svg-600/outlined/view_column.svg";
import VolumeOff from "@material-symbols/svg-600/outlined/volume_off-fill.svg";
import VolumeUp from "@material-symbols/svg-600/outlined/volume_up-fill.svg";
import Warning from "@material-symbols/svg-600/outlined/warning.svg";
import WandStars from "@material-symbols/svg-600/outlined/wand_stars.svg";

<template>
  {{#each USES as |group|}}
    <h3 class="docs-icons__use">{{group.use}}</h3>
    {{#if group.rule}}
      <p class="docs-icons__rule">{{group.rule}}</p>
    {{/if}}
    <ul class="docs-icons">
      {{#each group.icons as |i|}}
        <li>
          <i.svg width="1em" height="1em" fill="currentColor" aria-hidden="true" />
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

const copy = (file) => navigator.clipboard?.writeText(`@material-symbols/svg-600/${file}.svg`);

const USES = [
  {
    use: "Close or dismiss",
    rule: "Close takes something off the screen. It does not delete data. To delete data, use delete.",
    icons: [
      icon(
        Close,
        "outlined/close",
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
        "outlined/chevron_right",
        "At the start of a row that has children, such as a folder in a tree. It turns to point down while the row is open.",
      ),
      icon(
        KeyboardArrowDown,
        "outlined/keyboard_arrow_down",
        "At the end of a section header that expands in place, such as an accordion. It turns to point up while the section is open.",
      ),
      icon(
        ArrowDropDown,
        "outlined/arrow_drop_down",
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
        "outlined/chevron_left",
        "The previous item: a page of results, a month in a calendar, a slide, or the browser history in BrowserWindow.",
      ),
      icon(
        ChevronRight,
        "outlined/chevron_right",
        "The next item, in the same places as chevron_left.",
      ),
      icon(
        ArrowBack,
        "outlined/arrow_back",
        "Leave this view and go up to the view that opened it, such as from a detail page to its list. Put it at the start of a header.",
      ),
      icon(
        ArrowForward,
        "outlined/arrow_forward",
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
        "outlined/keyboard_double_arrow_left",
        "Collapse a panel on the left side.",
      ),
      icon(
        KeyboardDoubleArrowRight,
        "outlined/keyboard_double_arrow_right",
        "Expand a collapsed panel on the left side.",
      ),
      icon(
        ViewColumn,
        "outlined/view_column",
        "Change the layout of the panes, such as from one pane to two side by side.",
      ),
    ],
  },
  {
    use: "More actions",
    icons: [
      icon(
        Menu,
        "outlined/menu",
        "Open the main navigation of the app, usually on a narrow screen.",
      ),
      icon(
        MoreVert,
        "outlined/more_vert",
        "Open a menu of more actions for one item, such as a row or a card.",
      ),
    ],
  },
  {
    use: "Add, edit, and delete",
    icons: [
      icon(Add, "outlined/add", "Make a new item, such as a new tab or a new row."),
      icon(Edit, "outlined/edit", "Change an item that exists, such as to rename it."),
      icon(
        Delete,
        "outlined/delete",
        "Remove data for good. Ask the user to confirm, for example with InlineConfirmButton.",
      ),
      icon(NoteAdd, "outlined/note_add", "Make a new file or document."),
    ],
  },
  {
    use: "Selected or done",
    icons: [
      icon(
        Check,
        "outlined/check",
        "Next to the selected choice in a menu, or next to text that says a step passed.",
      ),
      icon(
        CheckCircle,
        "outlined/check_circle",
        "A success message, or a finished step, with no other text near it.",
      ),
    ],
  },
  {
    use: "Sort a column",
    rule: "Show one icon at a time in the column header.",
    icons: [
      icon(UnfoldMore, "outlined/unfold_more", "The column can sort, but it is not sorted now."),
      icon(ArrowUpward, "outlined/arrow_upward", "The column sorts from low to high."),
      icon(ArrowDownward, "outlined/arrow_downward", "The column sorts from high to low."),
    ],
  },
  {
    use: "Undo and redo",
    icons: [
      icon(Undo, "outlined/undo", "Reverse the last change."),
      icon(Redo, "outlined/redo", "Do again the change that undo reversed."),
    ],
  },
  {
    use: "Search",
    icons: [
      icon(
        Search,
        "outlined/search",
        "A button that opens search, or the start of a search field.",
      ),
    ],
  },
  {
    use: "Links that leave the app",
    icons: [
      icon(
        OpenInNew,
        "outlined/open_in_new",
        "After the text of a link that opens a new tab or a different site.",
      ),
    ],
  },
  {
    use: "Copy, share, download, and upload",
    icons: [
      icon(
        ContentCopy,
        "outlined/content_copy",
        "Copy text to the clipboard. Show check for a moment after the copy.",
      ),
      icon(Share, "outlined/share", "Send a link to a different person or app."),
      icon(Download, "outlined/download", "Save a file on the device."),
      icon(Upload, "outlined/upload", "Choose files on the device and add them."),
    ],
  },
  {
    use: "Files and folders",
    icons: [
      icon(Folder, "outlined/folder", "A folder that is closed."),
      icon(
        FolderOpen,
        "outlined/folder_open",
        "A folder that is open, or an action that opens a project.",
      ),
      icon(
        AccountTree,
        "outlined/account_tree",
        "Show the structure of the files, such as a button that shows a file tree.",
      ),
    ],
  },
  {
    use: "Packages and dependencies",
    icons: [
      icon(Package2, "outlined/package_2", "A package from a registry, such as npm."),
      icon(DeployedCode, "outlined/deployed_code", "A module, or a build that is ready to deploy."),
    ],
  },
  {
    use: "Code",
    rule: "Show the icon for what a click does, not for what is on the screen now.",
    icons: [
      icon(Code, "outlined/code", "Show the source code."),
      icon(CodeOff, "outlined/code_off", "Hide the source code."),
    ],
  },
  {
    use: "Media",
    icons: [
      icon(PlayArrow, "outlined/play_arrow", "Start the media."),
      icon(Pause, "outlined/pause", "Stop the media, and keep the position."),
      icon(SkipNext, "outlined/skip_next", "Go to the next track or step."),
      icon(VolumeUp, "outlined/volume_up-fill", "The sound is on. A click mutes it."),
      icon(VolumeOff, "outlined/volume_off-fill", "The sound is muted. A click turns it on."),
    ],
  },
  {
    use: "Window controls",
    icons: [
      icon(Remove, "outlined/remove", "Minimize a window."),
      icon(
        CropSquare,
        "outlined/crop_square",
        "Maximize a window, in a title bar with round corners.",
      ),
      icon(
        CropSquareSharp,
        "sharp/crop_square",
        "Maximize a window, in a Windows-style title bar with square corners.",
      ),
      icon(
        Fullscreen,
        "outlined/fullscreen",
        "Fill the whole screen. Maximize fills only the area of the app.",
      ),
      icon(FullscreenExit, "outlined/fullscreen_exit", "Leave full screen."),
      icon(Refresh, "outlined/refresh", "Load the content again."),
    ],
  },
  {
    use: "Light and dark theme",
    icons: [
      icon(LightMode, "outlined/light_mode-fill", "The light theme."),
      icon(DarkMode, "outlined/dark_mode-fill", "The dark theme."),
    ],
  },
  {
    use: "Status",
    icons: [
      icon(Info, "outlined/info", "Information that needs no action."),
      icon(Warning, "outlined/warning", "Something can go wrong, but the user can continue."),
      icon(ErrorIcon, "outlined/error", "Something failed, and the user must do something."),
    ],
  },
  {
    use: "Other",
    icons: [
      icon(Person, "outlined/person-fill", "A user, or an avatar with no picture."),
      icon(Settings, "outlined/settings", "Open the settings."),
      icon(
        DragIndicator,
        "outlined/drag_indicator",
        "A handle to drag an item to a different position.",
      ),
      icon(
        WandStars,
        "outlined/wand_stars",
        "An automatic change, such as to format code or to fix a problem.",
      ),
    ],
  },
];
```

## Motion

Some of the icons in nvp.ui's components move when their state changes:

- `arrow_drop_down` in Menu and MenuButton points up while the menu is open
- `chevron_right` in FileTree turns down while the folder is open
- `light_mode` and `dark_mode` in ThemeToggle turn in when the ball moves away
- `open_in_new` in ExternalLink moves toward its corner on hover and focus

With `prefers-reduced-motion`, the icons still change, but without the animation.

## Brand icons

Material Symbols doesn't have brand logos, so nvp.ui provides the GitHub and Ember [Logos](/Docs/8-data-display/logos) as components.
For any other brand, grab the SVG from the brand itself, and import it the same way as the other icons.

## Credit

Material Symbols are by Google, under the [Apache License 2.0](https://www.apache.org/licenses/LICENSE-2.0).
The Sparkles star was drawn for nvp.ui, and is under nvp.ui's MIT license.
The GitHub mark is from Octicons, under the MIT license. The Ember logo is a trademark of Tilde Inc.
