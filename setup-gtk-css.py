#!/usr/bin/env python3

import os


def setup_css(gtk):
    user_home = os.path.expanduser("~")
    target_path = os.path.expanduser(f"~/.config/{gtk}/gtk.css")
    source_path = os.path.join(user_home, f"willyhorizont.github.io/linux-debian-lxde/.config/{gtk}/gtk-no-csd.css")

    start_placeholder = "/* CSD rule start here */"
    end_placeholder = "/* CSD rule end here */"

    with open(source_path, "r", encoding="utf-8") as f:
        config_content = f.read().strip()

    wrapped_config = f"{start_placeholder}\n\n{config_content}\n\n{end_placeholder}"

    if os.path.exists(target_path):
        with open(target_path, "r", encoding="utf-8") as f:
            content = f.read()
    else:
        content = ""

    start_idx = content.find(start_placeholder)
    end_idx = content.find(end_placeholder)

    if start_idx != -1 and end_idx != -1 and end_idx > start_idx:
        end_idx += len(end_placeholder)
        updated_content = content[:start_idx] + wrapped_config + content[end_idx:]
    else:
        separator = "\n\n" if content and not content.endswith("\n") else ("\n" if content else "")
        updated_content = content + separator + wrapped_config + "\n"

    with open(target_path, "w", encoding="utf-8") as f:
        f.write(updated_content)


def main():
    setup_css("gtk-3.0")
    setup_css("gtk-4.0")

if __name__ == "__main__":
    main()
