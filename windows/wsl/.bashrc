# --- Aliases ---

# Basic shortcuts
alias ll='ls -alF --color=auto'
alias la='ls -A --color=auto'
alias l='ls -CF --color=auto'
alias .='explorer.exe .'
alias ..='cd ..'
alias ...='cd ../..'
alias t3='tree . -I "obj|bin|.idea|.git" -a'

# Git shortcuts
alias gs='git status'
alias ga='git add'
alias gc='git commit -m'
alias gp='git push'
alias gpt='git push --follow-tags'
alias gt='git tag -ma'
alias gd='git diff'

# Python virtualenv helper
alias venv='source .venv/bin/activate'

# --- Functions ---

# Quick mkcd - make directory and cd into it
mkcd () {
    mkdir -p "$1" && cd "$1"
}

# Copy text to clipboard
cb () {
    xsel --clipboard < $1
}

# Edit, save and source .bashrc
rc() {
  local rc="$HOME/.bashrc"
  vim "$rc" || return
  # shellcheck disable=SC1090
  source "$rc"
  echo "Sourced $rc"
}

mkrepo() {
  if [ $# -lt 1 ] || [ $# -gt 2 ]; then
    echo "usage: mkrepo <git-url> [dir]" >&2
    return 2
  fi

  git clone "$1" "$2"
  cd "$2"

  # Write files *inside* the new repo
  cat > "AUTHORS" <<'EOF'
First Name
Family Name
Login
Email Address
EOF

  cat > ".gitignore" <<'EOF'
*.a
*.lib
*.o
*.obj
*.out

.idea/
*~
*.DotSettings.user
EOF

  cat > ".clang-format" <<'EOF'
BasedOnStyle: LLVM
IndentWidth: 4 # Use 4 spaces for indentation
UseTab: Never # Do not use tab characters
BreakBeforeBraces: Allman # Place braces on a separate line
ColumnLimit: 80 # Maximum line width is 80 characters
EOF

  printf '# %s\n' "$2" > "README"

  git add AUTHORS .gitignore README .clang-format
  git commit -m "Add AUTHORS, .gitignore, README"
}

formatc() {
  find . -iname '*.h' -o -iname '*.c' | xargs clang-format -i
}

# Extract archives
extract () {
    if [ -f "$1" ] ; then
        case "$1" in
            *.tar.bz2)   tar xjf "$1"    ;;
            *.tar.gz)    tar xzf "$1"    ;;
            *.bz2)       bunzip2 "$1"    ;;
            *.rar)       unrar x "$1"    ;;
            *.gz)        gunzip "$1"     ;;
            *.tar)       tar xf "$1"     ;;
            *.tbz2)      tar xjf "$1"    ;;
            *.tgz)       tar xzf "$1"    ;;
            *.zip)       unzip "$1"      ;;
            *.Z)         uncompress "$1" ;;
            *.7z)        7z x "$1"       ;;
            *)           echo "'$1' cannot be extracted via extract()" ;;
        esac
    else
        echo "'$1' is not a valid file"
    fi
}

# This function is used to get the current git branch name
# It should not be deleted as it is used in `PS1`
parse_git_branch() {
  git branch 2>/dev/null | grep '*' | sed 's/* //'
}

PS1='\[\e[32m\]\u@\h\[\e[m\]:\[\e[34m\]\w\[\e[m\]$([[ $(parse_git_branch) ]] && echo " (\[\e[31m\]$(parse_git_branch)\[\e[m\])")\$ '
