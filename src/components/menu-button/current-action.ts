/**
 * An unknown or missing id falls back to the first action,
 * so a stale value from the URL or from storage still shows a usable button.
 */
export function currentAction<Action extends { id: string }>(
  actions: Action[] | undefined,
  selected: string | undefined,
): Action | undefined {
  return actions?.find((action) => action.id === selected) ?? actions?.[0];
}
