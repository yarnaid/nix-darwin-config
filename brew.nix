{ lib, ... }:
{
  # The domt4/autoupdate tap only installs the `brew autoupdate` *command*;
  # nix-darwin's homebrew module (brew bundle) never starts the launchd agent.
  # `brew autoupdate start` must run once to create it. Do it here, guarded on
  # status, so a fresh machine reproduces it and re-running switch is a no-op.
  # mkAfter → runs after the bundle has installed the tap. launchctl asuser +
  # sudo -u: the per-user agent must bootstrap in the user's GUI launchd
  # session, and Homebrew refuses to run as root (see rules/macos-darwin.md).
  system.activationScripts.postActivation.text = lib.mkAfter ''
    uid=$(/usr/bin/id -u yarnaid)
    brew=/opt/homebrew/bin/brew
    if [ -x "$brew" ]; then
      if /bin/launchctl asuser "$uid" /usr/bin/sudo -H -u yarnaid "$brew" autoupdate status 2>/dev/null | /usr/bin/grep -q "not configured"; then
        /bin/launchctl asuser "$uid" /usr/bin/sudo -H -u yarnaid "$brew" autoupdate start --upgrade --immediate >/dev/null 2>&1 || true
      fi
    fi
  '';

  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = false;
      upgrade = true;
      # Homebrew 6.0 turned HOMEBREW_REQUIRE_TAP_TRUST on by default, aborting the
      # activation `brew bundle` on any third-party tap. The bundle runs under
      # `sudo … env …` (only PATH preserved), so environment.variables can't reach
      # it — extraEnv injects the opt-out straight onto the command line.
      # ponytail: blanket opt-out; upstream may drop this var — switch to per-tap
      # `{ name = …; trusted = true; }` if it disappears.
      extraEnv.HOMEBREW_NO_REQUIRE_TAP_TRUST = "1";
      cleanup = "zap"; # Uninstall all programs not declared
      # nix-darwin ≥2026-06-18 emits `brew bundle --zap --force-cleanup` for
      # cleanup="zap": Homebrew 6 deprecated the old `--cleanup` flag, and
      # cleanup is now triggered non-interactively by `--force-cleanup` (the
      # module adds it itself). No extraFlags needed — passing --force-cleanup
      # here just duplicated it.
    };
    global = {
      brewfile = true;
      autoUpdate = true;
    };
    # Add taps (repositories)
    taps = [
      "lihaoyun6/tap"
      "wontaeyang/hrm"
      "wunderlandmedia/tap"
      "houmain/tap"
      "acarl005/formulas"
      "domt4/autoupdate"
      "lzt1008/powerflow"
      "jesseduffield/lazygit"
      "jstkdng/programs"
      "nikitabobko/tap"
      "jurplel/tap"
      "felixkratz/formulae"
      "rana-gmbh/netfluss"
      # "YT2627801900101023"
    ];
    # Add brews (packages)
    brews = [
      "espeak-ng"
      "pcaudiolib"
      "witr"
      "golangci-lint"
      "redis"
      "tree-sitter-cli"
      # "atop"
      "ccusage" # CLI tool for analyzing Claude Code usage from local JSONL files
      "mole" # Deep clean and optimize your Mac
      "carapace" # Multi-shell multi-command argument completer
      "gawk" # GNU awk utility
      "gnu-tar" # GNU version of the tar archiving utility
      "findutils" # Collection of GNU find, xargs, and locate
      "gnu-getopt" # Command-line option parsing utility — dep of: git-now
      "gnu-sed" # GNU implementation of the famous stream editor — dep of: quilt
      "coreutils" # GNU File, Shell, and Text utilities — dep of: quilt
      "diffutils" # File comparison utilities — dep of: quilt
      "grep" # GNU grep, egrep and fgrep
      "subversion" # Version control system designed to be a better CVS
      "rustup" # Rust toolchain installer
      "codecrafters-io/tap/codecrafters" # CodeCrafters CLI
      "mise" # Polyglot runtime manager (asdf rust clone)
      "swiftlint" # Tool to enforce Swift style and conventions
      "bat" # Clone of cat(1) with syntax highlighting and Git integration
      "btop" # Resource monitor. C++ version and continuation of bashtop and bpytop
      "eza" # Modern, maintained replacement for ls
      "ranger" # File browser
      "yazi" # Blazing fast terminal file manager written in Rust, based on async I/O
      # "zellij" # Pluggable terminal workspace, with terminal multiplexer as the base feature
      "nvm" # Manage multiple Node.js versions
      "pnpm" # Fast, disk space efficient package manager
      "podman" # Tool for managing OCI containers and pods — dep of: podman-compose
      "podman-compose" # Alternative to docker-compose using podman
      "bgrep" # Like grep but for binary strings
      "chezmoi" # Manage your dotfiles across multiple diverse machines, securely
      "make" # Utility for directing compilation
      "cmake" # Cross-platform make
      "curl" # Get a file from an HTTP, HTTPS or FTP server
      "duti" # CLI to set per-UTI default apps (used by defaultFolderHandler activation script)
      "e2fsprogs" # Utilities for the ext2, ext3, and ext4 file systems
      "entr" # Run arbitrary commands when files change
      "exiftool" # Perl lib for reading and writing EXIF metadata
      "fd" # Simple, fast and user-friendly alternative to find
      "ffmpeg" # Play, record, convert, and stream select audio and video codecs — dep of: ffmpegthumbnailer, mpv
      "ffmpegthumbnailer" # Create thumbnails for your video files
      "fftw" # C routines to compute the Discrete Fourier Transform — dep of: vips
      "flac" # Free lossless audio codec — dep of: ffmpegthumbnailer, libsndfile, mpv, rubberband, sox
      "fmt" # Open-source formatting library for C++ — dep of: ada-url, node, prettier, pyright, spdlog
      "fontconfig" # XML-based font configuration API for X Windows — dep of: cairo, chafa, djvu2pdf, ffmpegthumbnailer, fontforge +20 more
      "fontforge" # Command-line outline and bitmap font editor/converter
      "forgit" # Interactive git commands in the terminal
      "freetype" # Software library to render fonts — dep of: cairo, chafa, djvu2pdf, ffmpegthumbnailer, fontconfig +23 more
      "fzy" # Fast, simple fuzzy text selector with an advanced scoring algorithm
      "gcc" # GNU compiler collection — dep of: hdf5, libmatio, vips
      "gh" # GitHub command-line tool
      "git" # Distributed revision control system
      "git-delta" # Syntax-highlighting pager for git and diff output
      "git-extras" # Small git utilities
      "git-hooks-go" # Git hooks manager
      "git-imerge" # Incremental merge for git
      "git-now" # Light, temporary commits for git
      "git-recent" # Browse your latest git branches, formatted real fancy
      "git-when-merged" # Find where a commit was merged in git
      "glow" # Render markdown on the CLI
      "gnutls" # GNU Transport Layer Security (TLS) Library — dep of: ffmpegthumbnailer, gnupg, gpgme, gpgmepp, libmicrohttpd +4 more
      "go" # Open source programming language to build simple/reliable/efficient software
      "graphicsmagick" # Image processing tools collection
      "graphviz" # Graph visualization software from AT&T and Bell Labs — dep of: plantuml
      "hadolint" # Smarter Dockerfile linter to validate best practices
      "highlight" # Convert source code to formatted text with syntax highlighting
      "htop" # Improved top (interactive process viewer)
      "hyperfine" # Command-line benchmarking tool
      "imagemagick" # Tools and libraries to manipulate images in select formats — dep of: vips
      "iperf3" # Update of iperf: measures TCP, UDP, and SCTP bandwidth
      "jq" # Lightweight and flexible command-line JSON processor
      # "kanata" # Cross-platform software keyboard remapper for Linux, macOS and Windows
      "lame" # High quality MPEG Audio Layer III (MP3) encoder — dep of: ffmpeg, ffmpegthumbnailer, libsndfile, mpv, rubberband +1 more
      "lazygit" # Simple terminal UI for git commands
      "libexif" # EXIF parsing library — dep of: vips
      "ls-go" # A more colorful, user-friendly implementation of `ls` written in Go
      "lsd" # Clone of ls with colorful output, file type icons, and more
      "lua" # Powerful, lightweight programming language — dep of: fastfetch, highlight, luarocks
      "lua-language-server" # Language Server for the Lua language
      "luarocks" # Package manager for the Lua programming language
      "lzo" # Real-time data compression library — dep of: cairo, chafa, djvu2pdf, ffmpegthumbnailer, fontforge +18 more
      "mas" # Mac App Store command-line interface
      "marksman" # Language Server Protocol for Markdown
      "mpg123" # MP3 player for Linux and UNIX — dep of: ffmpegthumbnailer, libsndfile, mpv, rubberband, sox
      "mpv" # Media player based on MPlayer and mplayer2
      "mupdf" # Lightweight PDF and XPS viewer — dep of: pymupdf
      "ncdu" # NCurses Disk Usage
      "neovim" # Ambitious Vim-fork focused on extensibility and agility
      "netcat" # Utility for managing network connections
      "netpbm" # Image manipulation — dep of: graphviz, gts, plantuml
      "p7zip" # 7-Zip (high compression file archiver) implementation
      "pandoc" # Swiss-army knife of markup format conversion
      "pillow" # Friendly PIL fork (Python Imaging Library)
      "plantuml" # Draw UML diagrams
      "poppler" # PDF rendering library (based on the xpdf-3.0 code base) — dep of: pdftoipe, vips
      "prettier" # Code formatter for JavaScript, CSS, JSON, GraphQL, Markdown, YAML
      "pymupdf" # Python bindings for the PDF toolkit and renderer MuPDF
      "pyright" # Static type checker for Python
      "python-lsp-server" # Python Language Server for the Language Server Protocol
      "python-setuptools" # Easily download, build, install, upgrade, and uninstall Python packages
      "ripgrep" # Search tool like grep and The Silver Searcher — dep of: anomalyco/tap/opencode, codex, ripgrep-all
      "ripgrep-all" # Wrapper around ripgrep that adds multiple rich file types
      "rsync" # Utility that provides fast incremental file transfer
      "sevenzip" # 7-Zip is a file archiver with a high compression ratio
      "shared-mime-info" # Database of common MIME types
      "smartmontools" # SMART hard drive monitoring
      "socat" # SOcket CAT: netcat on steroids
      "stylua" # Opinionated Lua code formatter
      "terminal-notifier" # Send macOS User Notifications from the command-line
      "tmux" # Terminal multiplexer
      "tokei" # Program that allows you to count code, quickly
      "tree" # Display directories as trees (with optional color/HTML output)
      "unar" # Command-line unarchiving tools supporting multiple formats
      "uv" # Extremely fast Python package installer and resolver, written in Rust
      "viu" # Simple terminal image viewer written in Rust
      "watch" # Executes a program periodically, showing output fullscreen
      "websocat" # Command-line client for WebSockets
      "wget" # Internet file retriever
      "yarn" # JavaScript package manager
      "yq" # Process YAML, JSON, XML, CSV and properties documents from the CLI

      # other
      "cocoapods" # Dependency manager for Cocoa projects

      # ─── added by add_tools.sh ───
      "xh" # HTTPie на Rust, ~10× быстрее, тот же синтаксис
      "just" # запускалка project-команд, лучше Make
      "dust" # `du` с барами и UTF-8 деревом
      "bottom" # `btm` — современный TUI-монитор, UX лучше btop на macOS
      "bandwhich" # network usage per-process (нужен sudo)
      "glab" # GitLab CLI (для EPAM GitLab)
      "felixkratz/formulae/borders" # JankyBorders — рамки активного окна (formula, не cask)
      # "anomalyco/tap/opencode" # AI coding agent, built for the terminal

    ];
    # Add casks (macOS applications)
    casks = [
      "hammerspoon"
      "firefox"
      "tcp-viewer"
      "path-finder"
      "firefox"
      "zen"
      "mist"
      "steam"
      "netfluss"
      "devtunnel"

      "lihaoyun6/tap/airbattery"
      "vorssaint"
      "hrm"
      "aerospace"
      "alfred"
      "keyboard-maestro"
      # "brave-browser"
      "netnewswire"
      "supacode"
      "dayflow"
      "pairpods"
      "boltai"
      "aldente" # (AlDente) Menu bar tool to limit maximum charging percentage
      "ssh-config-editor" # (SSH Config Editor) Tool for managing the OpenSSH ssh client configuration file
      "macfuse" # (macFUSE) File system integration
      "typora" # (Typora) Configurable document editor that supports Markdown
      "devknife" # (DevKnife) Collection of handy developer tools
      "little-snitch" # (Little Snitch) Host-based application firewall
      "tiny-shield" # (Tiny Shield) Control and monitor network connections
      "macwhisper" # (MacWhisper) Speech recognition tool
      "jurplel/tap/instant-space-switcher" # (Instant Space Switcher) Fast macOS Space switching

      "libreoffice" # (LibreOffice) Free cross-platform office suite, fresh version
      # "keycastr" # (KeyCastr) Open-source keystroke visualiser
      "claude" # (Claude) Anthropic's official Claude AI desktop app
      # "claude-code"
      "antinote" # (Antinote) Temporary notes with calculations and extensible features
      "processspy" # (ProcessSpy) Process monitor
      "lasso-app" # (Lasso) Move and resize windows with mouse
      "soundsource" # (SoundSource) Sound and audio controller
      # "rectangle-pro" # (Rectangle Pro) Window snapping tool
      "adguard" # (AdGuard) Stand alone ad blocker
      # "codex" # (Codex) OpenAI's coding agent that runs in your terminal
      "basictex" # (BasicTeX) Compact TeX distribution as alternative to the full TeX Live / MacTeX
      "orbstack" # (OrbStack) Replacement for Docker Desktop
      "mouseless" # (Mouseless) Mouse control with the keyboard

      "istat-menus" # (iStats Menus) System monitoring app
      "reader" # (Readwise Reader) Save articles to read, highlight key content, and organise notes for review
      "bleunlock" # (BLEUnlock) Lock/unlock Apple computers using the proximity of a bluetooth low energy device
      "istherenet" # (IsThereNet) Your internet connection status at a glance
      "betterdisplay" # (BetterDisplay) Display management tool
      "coconutbattery" # (coconutBattery) Tool to show live information about the batteries in various devices
      "homerow" # (Homerow) Keyboard shortcuts for every button on your screen
      "launchcontrol" # (LaunchControl) Create, manage and debug system and user services
      "qbserve" # (Qbserve) Automatic time tracker
      "pearcleaner" # (Pearcleaner) Utility to uninstall apps and remove leftover files from old/uninstalled apps
      "betterzip" # (BetterZip) Utility to create and modify archives
      "arq" # (Arq) Multi-cloud backup application
      "zed" # (Zed) Multiplayer code editor
      "script-debugger" # (Script Debugger) Integrated development environment focused entirely on AppleScript
      "dropbox" # (Dropbox) Client for the Dropbox cloud storage service
      "forklift" # (ForkLift) Finder replacement and FTP, SFTP, WebDAV and Amazon s3 client
      "anytype" # (Anytype) Local-first and end-to-end encrypted notes app
      "reverso" # (Reverso) Text translation application
      "cleanshot" # (CleanShot) Screen capturing tool
      "ghostty" # (Ghostty) Terminal emulator that uses platform-native UI and GPU acceleration
      "proton-mail" # (Proton Mail) Client for Proton Mail and Proton Calendar
      "proton-mail-bridge" # (Proton Mail Bridge) Bridges Proton Mail to email clients supporting IMAP and SMTP protocols
      "protonvpn" # (ProtonVPN) VPN client focusing on security
      "proton-pass" # (Proton Pass) Desktop client for Proton Pass
      "vivaldi" # (Vivaldi) Web browser with built-in email client focusing on customization and control
      "airbuddy" # (AirBuddy) AirPods companion app
      "bettertouchtool" # (BetterTouchTool) Tool to customise input devices and automate computer systems
      "cleanmymac" # (CleanMyMac) Tool to remove unnecessary files and folders from disk
      "clop" # (Clop) Image, video and clipboard optimiser
      "dash" # (Dash) API documentation browser and code snippet manager
      "popclip" # (PopClip) Used to access context-specific actions when text is selected
      "devutils" # (DevUtils) All-in-one toolbox for developers
      "telegram-desktop" # (Telegram Desktop) Desktop client for Telegram messenger
      "telegram" # (Telegram Desktop) Desktop client for Telegram messenger
      "podman-desktop" # (Podman Desktop) Browse, manage, inspect containers and images
      "lm-studio" # (LM Studio) Discover, download, and run local LLMs
      "ollama-app" # (Ollama) Get up and running with large language models locally
      "balenaetcher" # (Etcher) Tool to flash OS images to SD cards & USB drives
      # "fsmonitor" # (FSMonitor) Visualize filesystem changes in realtime
      "dbeaver-community" # (DBeaver Community Edition) Universal database tool and SQL client
      "cursor" # (Cursor) Write, edit, and chat about your code with AI
      "karabiner-elements" # (Karabiner Elements) Keyboard customiser
      "git-credential-manager" # (Git Credential Manager) Cross-platform Git credential storage for multiple hosting providers
      "google-chrome" # (Google Chrome) Web browser
      "iina" # (IINA) Free and open-source media player
      "iterm2" # (iTerm2) Terminal emulator as alternative to Apple's Terminal app
      "itermai" # (iTerm2 AI Plugin) Enable generative AI features in iTerm2
      # "macpilot" # (MacPilot) Graphical user interface for the command terminal
      "mediainfo" # (MediaInfo) Display technical and tag data for video and audio files
      "mos" # (Mos) Smooths scrolling and set mouse scroll directions independently
      "postman" # (Postman) Collaboration platform for API development
      "sf-symbols" # (SF Symbols) Tool that provides consistent, highly configurable symbols for apps
      "sublime-text" # (Sublime Text) Text editor for code, markup and prose
      # "syntax-highlight" # (Syntax Highlight) Quicklook extension for source files
      "visual-studio-code" # (Microsoft Visual Studio Code, VS Code) Open-source code editor
      # "warp" # (Warp) Rust-based terminal
      "wezterm" # (WezTerm) GPU-accelerated cross-platform terminal emulator and multiplexer
      "zoom" # (Zoom) Video communication and virtual meeting platform
    ];
  };
}
