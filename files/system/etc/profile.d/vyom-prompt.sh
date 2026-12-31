# Vyom OS Obsidian & Gold Interactive Bash Prompt
if [ -n "${BASH_VERSION:-}" ] && [ -n "${PS1:-}" ]; then
  PS1='\[\e[38;2;236;192;110m\]\u\[\e[38;2;152;122;252m\]@\[\e[38;2;236;192;110m\]vyom-os\[\e[0m\]:\[\e[38;2;168;144;255m\]\w\[\e[38;2;242;204;128m\]\$ \[\e[0m\]'
fi
