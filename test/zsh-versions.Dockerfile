# The suite on an old zsh, as .github/workflows/zsh.yaml runs it (just test-zsh VERSION...): both
# passes as build steps, so nothing stays running and the packages' layer is kept for the next time.
ARG ZSH_VERSION
FROM zshusers/zsh:${ZSH_VERSION}

# (some of the images are built on Debian buster, whose packages are only in the archive now)
RUN . /etc/os-release; \
  if [ "$VERSION_ID" -lt 11 ]; then \
    c=$(sed -n 's/.*(\(.*\)).*/\1/p' /etc/os-release | head -n 1); \
    { echo "deb http://archive.debian.org/debian $c main"; \
      echo "deb http://archive.debian.org/debian-security $c/updates main"; } > /etc/apt/sources.list; \
  fi; \
  apt-get update && apt-get install -y git curl build-essential autoconf libncurses-dev

# (the module alone in a layer of its own: rebuilt only when its files change)
COPY modules /src/modules
COPY lib/helpers/-ftb-build-module /src/lib/helpers/
RUN cd /src && zsh -fc 'FZF_TAB_HOME=$PWD; fpath=($PWD/lib/helpers $fpath); autoload -Uz -- -ftb-build-module; -ftb-build-module'

COPY . /src
WORKDIR /src/test
ARG RUN_ID
RUN FZF_TAB_NO_MODULE=1 timeout 900 zsh -f ./runtests.zsh fzftab.ztst
RUN FZF_TAB_NO_MODULE=0 timeout 900 zsh -f ./runtests.zsh fzftab.ztst
