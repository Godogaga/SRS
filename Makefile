DRAWIO_VERSION ?= 33.0.9
REPO           ?= Godogaga/SRS
WORKFLOW       ?= publish.yml
GH             ?= gh
DRAWIO_BIN     ?= drawio
RENDER_OUT     ?= dist
SUDO           := $(shell test "$$(id -u)" = 0 && echo "" || echo sudo)

# Installed AppImage wrapper on Arch Linux lives in ~/.local/bin.
export PATH := $(HOME)/.local/bin:$(PATH)
export DRAWIO_BIN RENDER_OUT
ifdef PAGES_BASE_URL
export PAGES_BASE_URL
endif
ifdef GITHUB_REPOSITORY
export GITHUB_REPOSITORY
endif

.DEFAULT_GOAL := help

.PHONY: help install install-gh render site build release trigger watch status clean

help: ## Show available commands
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-14s %s\n", $$1, $$2}'

install: ## Install local requirements (draw.io Desktop + Xvfb for Debian, Fedora, Arch; brew on macOS)
	@set -e; command -v python3 >/dev/null 2>&1 || { echo "error: python3 is required"; exit 1; }; \
	if command -v $(DRAWIO_BIN) >/dev/null 2>&1; then \
	  echo "==> $(DRAWIO_BIN) already installed"; \
	else \
	  case "$$(uname -s)" in \
	    Linux) \
	      case "$$(uname -m)" in \
	        aarch64|arm64) DEB_ARCH=arm64; APPIMAGE_ARCH=arm64; RPM_ARCH=aarch64 ;; \
	        *)             DEB_ARCH=amd64; APPIMAGE_ARCH=x86_64; RPM_ARCH=x86_64 ;; \
	      esac; \
	      BASE="https://github.com/jgraph/drawio-desktop/releases/download/v$(DRAWIO_VERSION)"; \
	      . /etc/os-release 2>/dev/null || true; \
	      case "$$ID $$ID_LIKE" in \
	        *arch*) \
	          echo "==> Arch Linux ($$(uname -m)): installing draw.io dependencies + AppImage"; \
	          $(SUDO) pacman -Syu --noconfirm \
	            xorg-server-xvfb gtk3 nss nspr alsa-lib at-spi2-core \
	            cairo pango libcups libxkbcommon libxcomposite libxdamage \
	            libxfixes mesa libdrm libxshmfence; \
	          BIN_DIR="$$HOME/.local/bin"; \
	          mkdir -p "$$BIN_DIR"; \
	          curl -fsSL -o "$$BIN_DIR/drawio.AppImage" "$$BASE/drawio-$${APPIMAGE_ARCH}-$(DRAWIO_VERSION).AppImage"; \
	          chmod +x "$$BIN_DIR/drawio.AppImage"; \
	          APPIMAGE_ARGS=""; \
	          if [ -n "$${TERMUX_VERSION:-}" ] || ! { [ -e /dev/fuse ] && [ -w /dev/fuse ] && command -v fusermount >/dev/null 2>&1; }; then \
	            APPIMAGE_ARGS="--appimage-extract-and-run"; \
	          fi; \
	          printf '#!/bin/sh\nexec "$$HOME/.local/bin/drawio.AppImage" %s $${DRAWIO_APPIMAGE_ARGS:-} "$$@"\n' "$$APPIMAGE_ARGS" > "$$BIN_DIR/drawio"; \
	          chmod +x "$$BIN_DIR/drawio"; \
	          echo "==> draw.io wrapper: $$BIN_DIR/drawio ($${APPIMAGE_ARGS:-FUSE})" ;; \
	        *fedora*|*rhel*|*centos*) \
	          echo "==> Fedora/RHEL ($$(uname -m)): installing xvfb + draw.io RPM"; \
	          $(SUDO) dnf install -y xvfb; \
	          curl -fsSL -o /tmp/drawio.rpm "$$BASE/drawio-$${RPM_ARCH}-$(DRAWIO_VERSION).rpm"; \
	          $(SUDO) dnf install -y /tmp/drawio.rpm ;; \
	        *debian*|*ubuntu*) \
	          echo "==> Debian/Ubuntu ($$(uname -m)): installing xvfb + draw.io DEB"; \
	          $(SUDO) apt-get update; \
	          $(SUDO) apt-get install -y xvfb; \
	          curl -fsSL -o /tmp/drawio.deb "$$BASE/drawio-$${DEB_ARCH}-$(DRAWIO_VERSION).deb"; \
	          $(SUDO) apt-get install -y /tmp/drawio.deb ;; \
	        *) \
	          echo "Unsupported Linux distro ($$ID); install draw.io manually from https://github.com/jgraph/drawio-desktop/releases" >&2; \
	          exit 1 ;; \
	      esac ;; \
	    Darwin) \
	      echo "==> Installing draw.io Desktop via Homebrew"; \
	      brew install --cask drawio ;; \
	    *) \
	      echo "Unsupported OS; install draw.io Desktop manually from https://github.com/jgraph/drawio-desktop/releases" >&2; \
	      exit 1 ;; \
	  esac; \
	fi
	@echo "==> Local rendering requirements ready (python3 stdlib only, no pip packages)"

install-gh: ## Install GitHub CLI (needed for release and trigger)
	@set -e; if command -v $(GH) >/dev/null 2>&1; then \
	  echo "==> $(GH) already installed"; \
	else \
	  case "$$(uname -s)" in \
	    Linux) \
	      . /etc/os-release 2>/dev/null || true; \
	      case "$$ID $$ID_LIKE" in \
	        *arch*)    $(SUDO) pacman -Syu --noconfirm github-cli ;; \
	        *fedora*|*rhel*|*centos*) $(SUDO) dnf install -y gh ;; \
	        *debian*|*ubuntu*) $(SUDO) apt-get update && $(SUDO) apt-get install -y gh ;; \
	        *) echo "Install gh manually from https://cli.github.com/" >&2; exit 1 ;; \
	      esac ;; \
	    Darwin) brew install gh ;; \
	    *) echo "Install gh manually from https://cli.github.com/" >&2; exit 1 ;; \
	  esac; \
	fi

render: ## Render all .drawio diagrams to PNG, SVG and PDF in dist/
	./scripts/render_drawio.sh

site: render ## Build the GitHub Pages gallery and published URL list (dist/urls.md, site/)
	./scripts/build_site.py

build: site ## Local full build: render + site
	@echo "==> Ready: dist/ and site/"

release: build ## Create/update GitHub Release with everything (requires gh auth)
	./scripts/publish_release.sh

trigger: ## Trigger the remote GitHub Action (WATCH=1 to follow the run)
	$(GH) workflow run $(WORKFLOW) --repo $(REPO)
ifeq ($(WATCH),1)
	@$(MAKE) --no-print-directory watch
endif

watch: ## Watch the latest run of the publishing workflow
	@id=$$($(GH) run list --workflow $(WORKFLOW) --repo $(REPO) --limit 1 --json databaseId --jq '.[0].databaseId'); \
	test -n "$$id" || { echo "no workflow runs found" >&2; exit 1; }; \
	$(GH) run watch "$$id" --repo $(REPO) --exit-status

status: ## List recent workflow runs
	$(GH) run list --workflow $(WORKFLOW) --repo $(REPO) --limit 10

clean: ## Remove generated dist/, site/ and release/ folders
	rm -rf dist site release
