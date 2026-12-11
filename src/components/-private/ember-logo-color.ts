/**
 * The colors of the Ember brand guidelines: https://emberjs.com/logos/
 */
const COLORS = {
  red: "#DB3122",
  black: "#212121",
  white: "#FDFDFD",
} as const;

export type EmberLogoColor = keyof typeof COLORS;

export function emberLogoFill(color: EmberLogoColor | undefined): string {
  return COLORS[color ?? "red"];
}
