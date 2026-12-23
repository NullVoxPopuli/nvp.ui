import "./variables.css";
import "./focus.css";
import "./-private/kbd-hints.css";
import "./menu.css";

import ArrowDropDownSvg from "@material-symbols/svg-600/outlined/arrow_drop_down.svg";
import { modifier } from "ember-modifier";
import { Menu as PrimitiveMenu } from "ember-primitives/components/menu";

import { Icon } from "./-private/icon.gts";
import { Key } from "./keys.gts";

import type { TOC } from "@ember/component/template-only";
import type { ComponentLike, ModifierLike } from "@glint/template";
import type {
  ContentSignature as PrimitiveContentSignature,
  Signature as PrimitiveMenuSignature,
} from "ember-primitives/components/menu";

type PrimitiveBlock = PrimitiveMenuSignature["Blocks"]["default"][0];
type PrimitiveItems = PrimitiveContentSignature["Blocks"]["default"][0];

/**
 * The items that `<menu.Content>` yields.
 */
export interface MenuItems {
  Item: ComponentLike<{
    Element: HTMLButtonElement;
    Args: {
      onSelect?: (event: Event) => void;
      /**
       * Prevents selecting the item. It stays focusable, and a click does not close the menu.
       */
      disabled?: boolean;
    };
    Blocks: { default: [] };
  }>;
  LinkItem: ComponentLike<{
    /**
     * A `<button>` when `@disabled` is `true`.
     */
    Element: HTMLAnchorElement | HTMLButtonElement;
    Args: {
      href: string;
      /**
       * Renders a disabled button instead of a link. It stays focusable.
       */
      disabled?: boolean;
    };
    Blocks: { default: [] };
  }>;
  Separator: ComponentLike<{ Element: HTMLDivElement }>;
}

export interface Signature {
  Element: null;
  Args: {
    /**
     * The color of the trigger. `bare` removes the background, border, and shadow.
     */
    variant?: "primary" | "secondary" | "danger" | "default" | "bare";
    /**
     * Where the menu opens, as a floating-ui placement. Default: `"bottom-start"`.
     */
    placement?: PrimitiveMenuSignature["Args"]["placement"];
  };
  Blocks: {
    default: [
      {
        Trigger: ComponentLike<{ Element: HTMLButtonElement; Blocks: { default: [] } }>;
        /**
         * A modifier that makes any button the trigger. It adds no styles.
         */
        trigger: ModifierLike<{ Element: HTMLElement }>;
        Content: ComponentLike<{
          Element: HTMLDivElement;
          Blocks: {
            default: [MenuItems];
          };
        }>;
      },
    ];
  };
}

export const Menu: TOC<Signature> = <template>
  <PrimitiveMenu
    @placement={{if @placement @placement "bottom-start"}}
    @offsetOptions={{6}}
    as |menu|
  >
    {{yield
      (hash
        Trigger=(component StyledTrigger Trigger=menu.Trigger variant=@variant)
        trigger=menu.trigger
        Content=(component StyledContent Content=menu.Content isOpen=menu.isOpen)
      )
    }}
  </PrimitiveMenu>
</template>;

interface StyledTriggerSignature {
  Element: HTMLButtonElement;
  Args: {
    Trigger: PrimitiveBlock["Trigger"];
    variant?: Signature["Args"]["variant"];
  };
  Blocks: { default: [] };
}

const StyledTrigger: TOC<StyledTriggerSignature> = <template>
  <@Trigger class="nvp__menu__trigger" data-variant={{@variant}} ...attributes>
    {{yield}}
    <Icon @svg={{ArrowDropDownSvg}} class="nvp__menu__caret" />
  </@Trigger>
</template>;

const showPopover = modifier((element: HTMLElement) => {
  element.showPopover();
});

interface StyledContentSignature {
  Element: HTMLDivElement;
  Args: {
    Content: PrimitiveBlock["Content"];
    isOpen: boolean;
  };
  Blocks: { default: [MenuItems] };
}

const StyledContent: TOC<StyledContentSignature> = <template>
  <@Content class="nvp__menu__content surface elevation-xl" ...attributes as |items|>
    {{yield
      (hash
        Item=(component StyledItem Item=items.Item)
        LinkItem=(component StyledLinkItem LinkItem=items.LinkItem)
        Separator=(component StyledSeparator Separator=items.Separator)
      )
    }}
  </@Content>
  {{#if @isOpen}}
    {{! The menu content is in the top layer, and the hints anchor to it.
        An anchor is usable only when it is earlier in the top layer,
        so the hints join the top layer after the content. }}
    <div
      popover="manual"
      class="nvp__kbd-hints nvp__menu__kbd-hints surface elevation-lg"
      {{showPopover}}
    >
      press
      <Key>esc</Key>
      to close
    </div>
  {{/if}}
</template>;

interface StyledItemSignature {
  Element: HTMLButtonElement;
  Args: {
    Item: PrimitiveItems["Item"];
    onSelect?: (event: Event) => void;
    disabled?: boolean;
  };
  Blocks: { default: [] };
}

const StyledItem: TOC<StyledItemSignature> = <template>
  <@Item class="nvp__menu__item" @onSelect={{@onSelect}} @disabled={{@disabled}} ...attributes>
    {{yield}}
  </@Item>
</template>;

interface StyledLinkItemSignature {
  Element: HTMLAnchorElement | HTMLButtonElement;
  Args: {
    LinkItem: PrimitiveItems["LinkItem"];
    href: string;
    disabled?: boolean;
  };
  Blocks: { default: [] };
}

const StyledLinkItem: TOC<StyledLinkItemSignature> = <template>
  <@LinkItem class="nvp__menu__link-item" @href={{@href}} @disabled={{@disabled}} ...attributes>
    {{yield}}
  </@LinkItem>
</template>;

interface StyledSeparatorSignature {
  Element: HTMLDivElement;
  Args: {
    Separator: PrimitiveItems["Separator"];
  };
}

const StyledSeparator: TOC<StyledSeparatorSignature> = <template>
  <@Separator class="nvp__menu__separator" ...attributes />
</template>;
