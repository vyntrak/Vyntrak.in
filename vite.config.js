import fs from "node:fs";
import path from "node:path";
import { defineConfig } from "vite";

const projectRoot = process.cwd();

function getHtmlInputs(rootDir) {
  const htmlFiles = fs
    .readdirSync(rootDir)
    .filter((file) => file.endsWith(".html"));

  return htmlFiles.reduce((entries, file) => {
    const name = file === "index.html" ? "index" : file.replace(/\.html$/, "");
    entries[name] = path.resolve(rootDir, file);
    return entries;
  }, {});
}

function htmlPartialsPlugin() {
  const includePattern = /<include\s+src=["']([^"']+)["']\s*><\/include>/gi;

  const renderIncludes = (html, currentFile, chain = []) => {
    return html.replace(includePattern, (fullMatch, includeSrc) => {
      const includePath = includeSrc.startsWith("/")
        ? path.resolve(projectRoot, includeSrc.slice(1))
        : path.resolve(path.dirname(currentFile), includeSrc);

      if (!fs.existsSync(includePath)) {
        throw new Error(`Include file not found: ${includeSrc} (from ${currentFile})`);
      }

      if (chain.includes(includePath)) {
        throw new Error(
          `Circular include detected: ${[...chain, includePath].map((file) => path.relative(projectRoot, file)).join(" -> ")}`
        );
      }

      const includeContent = fs.readFileSync(includePath, "utf8");
      return renderIncludes(includeContent, includePath, [...chain, includePath]);
    });
  };

  return {
    name: "vyntrak-html-partials",
    enforce: "pre",
    transformIndexHtml: {
      order: "pre",
      handler(html, context) {
        const currentFile =
          context.filename ||
          path.resolve(
            projectRoot,
            (context.path || "/index.html").replace(/^\//, "")
          );

        return renderIncludes(html, currentFile, [currentFile]);
      },
    },
  };
}

export default defineConfig({
  appType: "mpa",
  plugins: [htmlPartialsPlugin()],
  build: {
    rollupOptions: {
      input: getHtmlInputs(projectRoot),
    },
  },
});
