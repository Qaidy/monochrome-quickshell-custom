source /usr/share/cachyos-zsh-config/cachyos-config.zsh

# Java 17 (for Android SDK)
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk
export PATH="$JAVA_HOME/bin:$PATH"

# Android SDK
export ANDROID_SDK_ROOT="$HOME/Android/Sdk"
export ANDROID_HOME="$ANDROID_SDK_ROOT"
export PATH="$ANDROID_SDK_ROOT/cmdline-tools/latest/bin:$PATH"
export PATH="$ANDROID_SDK_ROOT/platform-tools:$PATH"
export PATH="$ANDROID_SDK_ROOT/emulator:$PATH"

# Flutter SDK
export FLUTTER_ROOT="$HOME/.local/flutter"
export PATH="$FLUTTER_ROOT/bin:$PATH"


# Added by Antigravity CLI installer
export PATH="/home/qrh/.local/bin:$PATH"

# Hide username/hostname in prompt (show Arch icon + dir)
prompt_arch() {
  PROMPT='%F{white} %~ %f%# '
  RPROMPT=''
}
prompt_arch
