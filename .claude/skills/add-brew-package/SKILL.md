---
name: add-brew-package
description: Add a Homebrew package to brew.sh, and its MacPorts equivalent to ports.sh, in the correct category section with a descriptive comment
disable-model-invocation: true
---

# Add Brew Package

Add a new Homebrew package to `brew.sh`, placed in the correct category section with a descriptive comment matching the existing style.

## Arguments

The user should provide:
- Package name (required)
- Category hint (optional — if not provided, determine from the package type)

## Workflow

1. **Verify the package exists** by running `brew info <package>` to get the description
2. **Read `brew.sh`** to understand the current section organization:
   - Core Unix Utilities
   - Networking & Security Tools
   - Search & Text Processing (other useful tools section)
   - Vendor tools (AWS, GitHub)
   - Infrastructure tools (Terraform, Helm)
   - Container tools (Docker)
   - Kubernetes tools
   - Databases and data tools
   - Mac windows management tools
   - IDEs
   - Version Managers
   - Build tools
   - Shell (zsh, oh-my-zsh, plugins)
   - Browsers
   - Chat tools
   - Productivity tools
3. **Determine the correct section** based on the package's purpose
4. **Add the package** with a comment matching the style: `#description\nbrew install <package>`
5. **Mirror it in `ports.sh`** (MacPorts, for Intel Macs), in the same section:
   - For a formula, find the MacPorts name with `port info <name>` if MacPorts is installed, or `curl -s https://ports.macports.org/api/v1/ports/<name>/`. Add `port_install <port-name>`, with `(brew: <formula>)` in the comment if the names differ.
   - For a versioned tool (MacPorts' unversioned port is an obsolete stub pointing at e.g. `kubectl-1.37`), use `port_install_versioned <name>` instead of `port_install`.
   - For a cask, add the cask name to the `CASKS` list instead.
   - If MacPorts has no port, add a comment saying so rather than skipping silently.
6. **Show the user** the exact insertion points and the lines added in both files

## Style Guide

Match the existing comment style in brew.sh:
- Comments start with `#` (no space after `#` for section-inline comments)
- Each package gets a one-line description comment above the `brew install` line
- Keep alphabetical order within sections where possible
