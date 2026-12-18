// Each entry contains a display name, description and SVG icon path.
const groups = {
  Terminal: [
    ["Ghostty", "A fast terminal with Cascadia Code and a shared color scheme.", "M4 21V10a8 8 0 0 1 16 0v11l-4-3-4 3-4-3z M9 10v2m6-2v2"],
    ["Kitty", "A GPU-powered terminal with keyboard shortcuts for splits and tabs.", "M4 11V3l5 4h6l5-4v8q4 10-8 10T4 11 M9 12v1m6-1v1m-4 3h2"],
    ["Starship", "Shows Git status and project context in the shell prompt.", "M3 11l7-2Q15 2 22 2q0 7-7 12l-2 7-3-5z M7 17l-4 4m12-13h1"],
    ["Cascadia Code NF", "The default Nerd Font in Kitty and Ghostty.", "M2 19L9 4l7 15M5 14h8m5-4h4m-2-2v10"],
    ["JetBrains Mono Nerd Font", "A second coding font with built-in symbols for terminal prompts.", "M3 5h18M12 5v14m-4 0h8M3 9V5m18 4V5"]
  ],
  Editing: [
    ["Neovim", "A keyboard-driven editor with my own plugin configuration.", "M3 20V6l4-3 10 15V3l4 3v14l-4 2L7 8v13z"],
    ["Leaf", "Preview Markdown files in a dedicated viewer with the Moonfly theme.", "M4 19Q0 5 21 3q0 20-17 16ZM2 22L15 9"],
    ["markdownlint-cli", "Check Markdown files for inconsistent formatting.", "M4 2h12l4 4v16H4zM8 14l3 3 5-6"],
    ["nvim-mcp", "Connect AI assistants to Neovim through MCP.", "M9 7H3v10h6m6-10h6v10h-6M7 12h10"]
  ],
  Git: [
    ["Lazygit", "Stage changes, review diffs and manage branches in the terminal.", "M6 3v18m0-8Q18 13 18 6M4 3h4v3H4zm12 0h4v3h-4zM4 18h4v3H4z"],
    ["GitHub CLI", "Review pull requests and manage issues from the shell.", "M3 4h18v16H3zM7 9l3 3-3 3m6 0h4"],
    ["Delta", "Highlight syntax and changed lines in Git diffs.", "M12 3L2 21h20zM9 16h6"]
  ],
  Shell: [
    ["fzf", "Fuzzy search command history, files and directories.", "M17 10a7 7 0 1 1-14 0 7 7 0 1 1 14 0zm-2 5 6 6"],
    ["lsd", "Add icons and colors to directory listings.", "M2 6h8l2 3h10v11H2z"],
    ["eza", "Explore directory trees and file metadata.", "M5 3v15h5M5 7h5m3-2h8v4h-8zm0 11h8v4h-8z"],
    ["bat", "Read source files with syntax highlighting and line numbers.", "M5 2h10l4 4v16H5zM9 10h6m-6 4h4m-4 4h6"],
    ["z", "Jump to frequently visited directories by name.", "M4 5h16L4 19h16"],
    ["Zsh syntax highlighting", "Color commands as you type to help spot mistakes.", "M4 15L16 3l5 5L9 20H4zM3 22h18"]
  ],
  Development: [
    ["Homebrew", "Install and maintain the packages listed in the Brewfile.", "M4 5h13v16H4zM17 8h4v8h-4M9 9v8m4-8v8"],
    ["Node.js", "Run JavaScript projects and command-line tools.", "M12 2l9 5v10l-9 5-9-5V7zM9 15V9l6 6V9"],
    ["nvm", "Switch Node.js versions between projects.", "M3 7h17l-4-4M21 17H4l4 4"],
    ["Rust & Cargo", "Build Rust projects and install utilities through Cargo.", "M3 7l9-5 9 5v10l-9 5-9-5zM3 7l9 5 9-5m-9 5v10"],
    ["CMake", "Generate build files for native projects.", "M12 2L2 21h20zM12 2v12L2 21m10-7 10 7"],
    ["clang-format", "Format C and C++ source files consistently.", "M8 6l-6 6 6 6m8-12 6 6-6 6M14 3l-4 18"]
  ],
  Containers: [
    ["Docker Desktop", "Build images and run containers locally on macOS.", "M2 13h16l4-3q-2 11-12 11-6 0-8-8zM5 13V9h12v4M9 13V5h4v8"],
    ["Lazydocker", "Inspect container logs, services and resource usage in the terminal.", "M2 4h20v16H2zM2 12h5l3-4 4 8 3-4h5"],
    ["Apple container", "Run Linux containers in lightweight virtual machines on Apple silicon.", "M2 7l10-5 10 5-10 5zM2 12l10 5 10-5M2 17l10 5 10-5"]
  ],
  Media: [
    ["VLC", "Play local video and audio files.", "M10 3h4l5 15H5zM3 18h18v3H3zM9 8h6m-8 5h10"]
  ]
};

const filters = document.querySelector("#filters");
const search = document.querySelector("input");
const grid = document.querySelector("#grid");
let active = "All";

function render() {
  for (const button of filters.children) {
    button.setAttribute("aria-pressed", button.textContent === active);
  }
  const query = search.value.trim().toLowerCase();
  const matches = Object.entries(groups)
    .filter(([category]) => active === "All" || category === active)
    .flatMap(([, tools]) => tools)
    .filter(([name, description]) => (name + " " + description).toLowerCase().includes(query));

  document.querySelector("output").textContent = matches.length;
  grid.innerHTML = matches.map(([name, description, path]) => `
    <article>
      <h3><svg viewBox="0 0 24 24" aria-hidden="true" fill="none" stroke="currentColor"
        stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="${path}"/></svg>${name}</h3>
      <p>${description}</p>
    </article>`).join("") || "<p>No matches. Try another category or search term.</p>";
}

for (const category of ["All", ...Object.keys(groups)]) {
  const button = document.createElement("button");
  button.textContent = category;
  button.onclick = () => {
    active = category;
    render();
  };
  filters.append(button);
}
search.oninput = render;
render();
