/**
 * A full URL stays as it is, so a link can go to an issue, a file, or GitHub Enterprise.
 * Anything else is an "org/repo" name on github.com.
 */
export function githubUrl(repo: string): string {
  if (/^https?:\/\//.test(repo)) return repo;

  return `https://github.com/${repo.replace(/^\/+|\/+$/g, "")}`;
}
