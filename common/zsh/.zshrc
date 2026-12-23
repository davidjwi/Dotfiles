alias c='clear'
alias ~='cd $HOME'
alias ..='cd ..'
alias cd..='cd ..'

alias ...='cd ../../'


alias cp='cp -v'
alias mkdir='mkdir -v'
alias rm='rm -v'
alias ln='ln -v'

alias pm='python manage.py'
alias pmr='python manage.py runserver'

# Per-project tool versions and env vars (installed by Homebrew on macOS)
command -v mise   >/dev/null && eval "$(mise activate zsh)"
command -v direnv >/dev/null && eval "$(direnv hook zsh)"
