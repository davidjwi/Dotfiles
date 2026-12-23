# Shared base for project dev containers: zsh, git, mise, Node and Claude Code,
# with an outbound firewall. Build it with devcontainer/build.sh.
FROM mcr.microsoft.com/devcontainers/base:trixie

# stow is preinstalled because install.sh can't use sudo in here (see below).
RUN apt-get update \
  && apt-get install -y --no-install-recommends stow iptables ipset iproute2 jq ripgrep vim \
  && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL https://mise.run | MISE_INSTALL_PATH=/usr/local/bin/mise sh

USER vscode
ENV PATH=/home/vscode/.local/bin:/home/vscode/.local/share/mise/shims:$PATH
RUN mise use -g node@lts \
  && curl -fsSL https://claude.ai/install.sh | CLAUDE_CONFIG_DIR=/tmp/claude-install bash \
  && mkdir -p /home/vscode/.claude

# The upstream image gives vscode passwordless sudo, which would let an agent
# switch the firewall off. Allow only the firewall script, without arguments.
USER root
COPY init-firewall.sh /usr/local/bin/init-firewall.sh
RUN chmod 0755 /usr/local/bin/init-firewall.sh \
  && rm -f /etc/sudoers.d/vscode \
  && echo 'vscode ALL=(root) NOPASSWD: /usr/local/bin/init-firewall.sh ""' > /etc/sudoers.d/firewall \
  && chmod 0440 /etc/sudoers.d/firewall \
  && visudo -c
