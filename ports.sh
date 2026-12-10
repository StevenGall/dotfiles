#!/usr/bin/env bash

# Install command-line tools using MacPorts, for Intel Macs.
#
# Homebrew no longer supports Intel Macs (its installer refuses them), so this
# script mirrors brew.sh using MacPorts. Sections are in the same order as
# brew.sh: when you add a package to one, add it to the other.
# Apple Silicon Macs keep using brew.sh. setup.sh picks the right one.
#
# Port names that differ from the Homebrew formula are noted in the comments.
# Versioned tools (terraform, kubectl, helm) are installed by looking up the
# current version their unversioned port points to, and then made the default
# with `port select`.

if ! command -v port >/dev/null 2>&1; then
	echo "MacPorts is not installed."
	echo "Download the installer for your macOS version from https://www.macports.org/install.php,"
	echo "run it, open a new terminal, and run this script again."
	exit 1
fi

# Keep going when one port fails, and list the failures at the end.
FAILED=()
function port_install() {
	if ! sudo port -N install "$@"; then
		FAILED+=("$*")
	fi
}

# Install the current version of a versioned tool and make it the default.
# MacPorts keeps the unversioned name (e.g. kubectl) as a stub that points at
# the current versioned port (e.g. kubectl-1.37).
function port_install_versioned() {
	local name="$1"
	local current
	current=$(port -q info --replaced_by "$name" 2>/dev/null | tr -d '[:space:]')
	port_install "${current:-$name}"
	port_select_newest "$name"
}

# Make the newest installed version of a versioned tool the default.
function port_select_newest() {
	local group="$1"
	local newest
	newest=$(port select --list "$group" 2>/dev/null | awk 'NR>1 && $1!="none" {c=$1} END {print c}')
	if [ -n "$newest" ]; then
		sudo port select --set "$group" "$newest"
	fi
}

# Ask for the administrator password up front.
sudo -v

# Make sure we're using the latest MacPorts and port definitions.
sudo port selfupdate

# Upgrade any already-installed ports.
sudo port -N upgrade outdated

# MacPorts installs everything under /opt/local.
PORT_PREFIX=/opt/local

# Install GNU core utilities (those that come with macOS are outdated).
# Installs the GNU core utilities (like ls, cp, mv, cat, date, etc.). MacPorts adds a `g` prefix (gls, gdate); the unprefixed versions are in /opt/local/libexec/gnubin.
port_install coreutils
sudo ln -sf "${PORT_PREFIX}/bin/gsha256sum" "${PORT_PREFIX}/bin/sha256sum"

# Installs a collection of additional small, useful Unix utilities that aren't part of coreutils, like sponge, ts and vidir.
port_install moreutils
# Installs the GNU versions of find, locate, updatedb, and xargs.
port_install findutils

# Installs a more recent version of the Bash shell than the one typically included with macOS.
port_install bash
# Provides enhanced programmable tab completion for the Bash shell. (brew: bash-completion2)
port_install bash-completion

# Switch to using MacPorts bash as default shell
if ! grep -qF "${PORT_PREFIX}/bin/bash" /etc/shells; then
	echo "${PORT_PREFIX}/bin/bash" | sudo tee -a /etc/shells
	chsh -s "${PORT_PREFIX}/bin/bash"
fi

# Installs a non-interactive command-line utility for downloading files from the web (HTTP, HTTPS, FTP).
port_install wget

# Install more recent versions of some macOS tools.
# Installs the GNU version of grep.
port_install grep
# Installs a more recent version of OpenSSH (client and server tools like ssh, scp, sshd).
port_install openssh
# Installs a terminal multiplexer. Allows managing multiple terminal sessions within a single window.
port_install tmux
# Installs the GNU Multiple Precision Arithmetic Library, required by programs needing large number calculations.
port_install gmp

# Install some networking tools
# Installs a suite of tools for auditing Wi-Fi network security.
port_install aircrack-ng
# Installs a port knocking client to trigger firewall rules by sending packets to specific ports in sequence.
port_install knock
# Installs Network Mapper (Nmap), a tool for network exploration, security auditing, and port scanning.
port_install nmap

# Install other useful tools.
# Installs the ubiquitous distributed version control system.
port_install git
# Installs a command-line search tool optimized for programmers, similar to grep.
port_install ack
# Installs an extremely fast command-line search tool that recursively searches directories for a regex pattern.
port_install ripgrep
# Installs Ghostscript, an interpreter for PostScript language and PDF files. (brew: gs)
port_install ghostscript
# Installs a text-based web browser for terminal environments.
port_install lynx
# Installs Pipe Viewer, a tool for monitoring the progress of data through a pipeline.
port_install pv
# Installs a utility for renaming multiple files using specified rules (often regex).
port_install rename
# Installs Readline Wrapper, providing editing, history, and completion for commands that lack it.
port_install rlwrap
# Installs a script to copy your SSH public key to a remote machine's authorized_keys file.
port_install ssh-copy-id
# Installs a utility to list directory contents in a tree-like format.
port_install tree
# Installs a visual binary diff tool to compare binary files.
port_install vbindiff
# Installs jq, a lightweight and flexible command-line JSON processor.
port_install jq
# Installs httpie, a command-line HTTP client that makes CLI requests easy.
port_install httpie
# Installs shfmt, a shell script formatter for bash/zsh/sh scripts.
port_install shfmt
# Installs htop, an interactive process viewer for Unix systems.
port_install htop
# Installs grpcurl, a command-line tool for interacting with gRPC servers.
port_install grpcurl
#watch is a command-line utility for monitoring the output of a command over time.
port_install watch
#pygments is a syntax highlighting library used by oh-my-zsh plugins like common-aliases. (brew: pygments)
port_install py-pygments
port_select_newest pygments

#Install vendor tools
#AWS CLI (brew: awscli). Installs as aws-3.x; `port select` makes it plain `aws`.
port_install py-awscli2
port_select_newest awscli
#GitHub CLI
port_install gh

#infrastructure tools
#terraform (MacPorts: current terraform-1.x, made the default with `port select`)
port_install_versioned terraform
#generate documentation from terraform code
port_install terraform-docs
#terraform-provider-aws and terraform-provider-kubernetes are not in MacPorts; `terraform init` downloads providers itself.
# Helm is a package manager for Kubernetes.
port_install_versioned helm

#Install container tools
#Docker CLI. Like brew.sh, this is the client only: you still need a Docker engine such as Docker Desktop or colima.
port_install docker
# Installs a command-line tool for defining and running multi-container applications.
port_install docker-compose

# Kubernetes tools
#Kubernetes CLI - The standard command-line tool for Kubernetes.
port_install_versioned kubectl
#Kubectx switches between clusters. The MacPorts port also installs kubens, for switching between namespaces.
port_install kubectx

#stern is a tool for filtering and following Kubernetes logs.
port_install stern

# Databases and data tools
#pgcli is a command-line tool for interacting with PostgreSQL databases.
port_install pgcli
#psql is the standard command-line interface for PostgreSQL. (brew: postgresql; MacPorts ports are versioned)
port_install postgresql18
port_select_newest postgresql

#Python Node and Java Version Managers
#nvm (Node Version Manager)
port_install nvm
#pyenv is not in MacPorts, so use its official installer (clones into ~/.pyenv).
if [ ! -d "${HOME}/.pyenv" ]; then
	git clone https://github.com/pyenv/pyenv.git "${HOME}/.pyenv"
fi
#sdkman is not in MacPorts, so use its official installer (installs into ~/.sdkman).
if [ ! -d "${HOME}/.sdkman" ]; then
	curl -s "https://get.sdkman.io?rcupdate=false" | bash
fi

#build tools
#gradle is a build automation tool for multi-language software development.
port_install gradle
#sbt is a build tool for Scala and Java projects.
port_install sbt

#zsh is a powerful shell that is highly customizable and provides a rich set of features.
port_install zsh
#oh-my-zsh is installed by ohmyz.sh, not by a package manager.
#zsh-syntax-highlighting is a plugin for zsh that adds syntax highlighting to the command line.
port_install zsh-syntax-highlighting
#zsh-autosuggestions is a plugin for zsh that adds autosuggestions to the command line.
port_install zsh-autosuggestions
#zsh-completions is a plugin for zsh that adds completions to the command line.
port_install zsh-completions

#Install productivity tools
port_install 1password-cli

# GUI apps
# MacPorts has few desktop apps. If Homebrew is still installed on this Intel Mac (the last
# release that supports Intel, with auto-update off), use its casks for them. Otherwise,
# download these apps from their websites.
CASKS=(
	sourcetree
	rectangle
	visual-studio-code
	cursor
	intellij-idea
	datagrip
	android-studio
	iterm2
	google-chrome
	firefox
	slack
	zoom
	claude
	1password
	drawio
	elgato-control-center
	elgato-stream-deck
	font-roboto
	font-roboto-mono
	font-roboto-slab
)
if command -v brew >/dev/null 2>&1; then
	export HOMEBREW_NO_AUTO_UPDATE=1
	for cask in "${CASKS[@]}"; do
		if ! brew install --cask "$cask"; then
			FAILED+=("cask: $cask")
		fi
	done
else
	echo "Homebrew isn't installed, so install these apps yourself: ${CASKS[*]}"
fi

#Remove inactive versions of ports.
if [ -n "$(port -q installed inactive 2>/dev/null)" ]; then
	sudo port -N uninstall inactive
fi

if [ ${#FAILED[@]} -gt 0 ]; then
	echo ""
	echo "These failed to install:"
	printf '  %s\n' "${FAILED[@]}"
fi
