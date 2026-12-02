#!/usr/bin/env python3

import os


def main():
    sudo_user = os.environ.get("SUDO_USER")
    user_home = os.path.expanduser(f"~{sudo_user}") if sudo_user else os.path.expanduser("~")

    is_root = os.geteuid() == 0

    if is_root:
        target_path = "/root/.bashrc"
        source_path = os.path.join(user_home, "willyhorizont.github.io/linux-debian-lxde/root/.bashrc")
    else:
        target_path = os.path.expanduser("~/.bashrc")
        source_path = os.path.join(user_home, "willyhorizont.github.io/linux-debian-lxde/.bashrc")

    start_placeholder = "# -- willyhorizont.github.io config start here --"
    end_placeholder = "# -- willyhorizont.github.io config end here --"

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


if __name__ == "__main__":
    main()
