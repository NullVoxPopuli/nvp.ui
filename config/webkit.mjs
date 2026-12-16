/** Safari runs only on macOS, so CI tests Safari's engine through Playwright's Linux WebKit build. */
import { webkit } from "playwright";

const url = process.argv.at(-1);

const browser = await webkit.launch();
const page = await browser.newPage({ viewport: { width: 1440, height: 900 } });

/** With the browser closed, nothing keeps Node alive, so the process ends. */
const close = () => browser.close();

process.on("SIGTERM", close);
process.on("SIGINT", close);

await page.goto(url);
