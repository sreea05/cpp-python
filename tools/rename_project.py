#!/usr/bin/env python3
"""Rename this template's project, C++ namespace, repository and author.

Usage, from the repository root of a fresh copy of the template, with no
uncommitted changes:

    tools/rename_project.py --package my_lib --namespace mylib \\
        [--repo owner/my-lib] [--author "Your Name"] [--email you@example.com]

--package    replaces core_lib: the CMake project and target, the C++ include
             folder, the Python package and its distribution name.
--namespace  replaces core: the C++ namespace (core::), the prefix of the CMake
             options (CORE_*), and of the warnings target and Doxygen groups
             (core_warnings, core_classes, ...). The compiled module stays _core.
--repo       replaces the template's GitHub repository (sreea05/cpp-python) in
             the README's badge and clone command, and its name elsewhere.
--author     replaces the template author (sreea05) in LICENSE, the package
             metadata and the Sphinx config.
--email      replaces the template author's email in the package metadata.

It edits the text of every file git tracks (except itself), renames files and
folders with git mv, removes the README's "Using this template" section, and
reformats the code if `just install` has been run. Then it prints what to run
next. It needs only the standard library.
"""

from __future__ import annotations

import argparse
import keyword
import re
import shutil
import subprocess
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent

OLD_PACKAGE = "core_lib"
OLD_REPO = "sreea05/cpp-python"
OLD_AUTHOR = "sreea05"
OLD_EMAIL = "258596614+sreea05@users.noreply.github.com"

THIS_FILE = "tools/rename_project.py"
# The README section between these markers is about the template; it is removed.
TEMPLATE_SECTION = re.compile(r"<!-- template:start -->.*?<!-- template:end -->\n*", re.S)

IDENTIFIER = re.compile(r"[a-z][a-z0-9_]*")
# Names the generated code already uses, which a new name must not collide with.
RESERVED = {"_core", "core", "core_lib", "py", "pybind11", "std", "eigen", "spdlog", "fmt", "gtest"}


def git(*args: str) -> str:
    """Run git in the repository root and return its output."""
    result = subprocess.run(
        ["git", "-C", str(REPO_ROOT), *args], capture_output=True, text=True, check=True
    )
    return result.stdout


def fit_rst_underlines(text: str) -> str:
    """Lengthen reStructuredText title underlines that a longer name outgrew."""
    lines = text.split("\n")
    for i in range(1, len(lines)):
        title, underline = lines[i - 1], lines[i]
        if (
            title.strip()
            and underline
            and set(underline) <= set("=-~^\"'`#*+")
            and len(set(underline)) == 1
            and len(underline) < len(title)
        ):
            lines[i] = underline[0] * len(title)
    return "\n".join(lines)


def check_identifier(kind: str, name: str) -> None:
    """Exit with a message unless *name* is a usable lowercase identifier."""
    if not IDENTIFIER.fullmatch(name):
        sys.exit(f"{kind} {name!r}: use lowercase letters, digits and _, starting with a letter")
    if keyword.iskeyword(name) or name in RESERVED:
        sys.exit(f"{kind} {name!r}: this name is reserved; choose another")


def replacements(args: argparse.Namespace) -> list[tuple[re.Pattern[str], str]]:
    """The (pattern, replacement) pairs to apply, in order."""
    ns = args.namespace
    pairs: list[tuple[str, str]] = []
    # Longest and most specific first: the email and repository contain the author.
    if args.email:
        pairs.append((re.escape(OLD_EMAIL), args.email))
    if args.repo:
        pairs.append((re.escape(OLD_REPO), args.repo))
        pairs.append((r"\bcpp-python\b", args.repo.split("/")[1]))
    if args.author:
        pairs.append((re.escape(OLD_AUTHOR), args.author))
    pairs += [
        # The package: everywhere, including core_libd, core_libConfig, ...
        (OLD_PACKAGE, args.package),
        # uv.lock spells the project name with a hyphen.
        (r'name = "core-lib"', f'name = "{args.package.replace("_", "-")}"'),
        # The namespace, only where it is the C++ namespace or its prefix.
        (r"\bcore::", f"{ns}::"),
        (r"\bnamespace core\b", f"namespace {ns}"),
        (r"\bcore_(warnings|classes|functions|types)\b", rf"{ns}_\1"),
        (r"\b_core_(cmake_dir|vcpkg_manifest)\b", rf"_{ns}_\1"),
        (r"\bCORE_([A-Z_]+)\b", rf"{ns.upper()}_\1"),
        (r"`core`", f"`{ns}`"),
    ]
    return [(re.compile(p), r) for p, r in pairs]


def main() -> None:
    """Parse the arguments, then rewrite and rename the tracked files."""
    parser = argparse.ArgumentParser(
        description="Rename this template's project, C++ namespace, repository and author."
    )
    parser.add_argument("--package", required=True, help="replaces core_lib")
    parser.add_argument("--namespace", required=True, help="replaces the C++ namespace core")
    parser.add_argument("--repo", help="GitHub owner/name, replaces sreea05/cpp-python")
    parser.add_argument("--author", help="replaces the author sreea05")
    parser.add_argument("--email", help="replaces the author's email")
    args = parser.parse_args()

    check_identifier("--package", args.package)
    check_identifier("--namespace", args.namespace)
    if args.repo and not re.fullmatch(r"[\w.-]+/[\w.-]+", args.repo):
        sys.exit(f"--repo {args.repo!r}: use the form owner/name")
    if git("status", "--porcelain", "--untracked-files=no"):
        sys.exit("Commit or stash your changes first, so the rename is one reviewable diff.")
    if not (REPO_ROOT / "python" / "src" / OLD_PACKAGE).is_dir():
        sys.exit(f"python/src/{OLD_PACKAGE} not found: has the project already been renamed?")

    rules = replacements(args)
    changed = 0
    for name in git("ls-files", "-z").split("\0"):
        path = REPO_ROOT / name
        if not name or name == THIS_FILE or path.is_symlink() or not path.is_file():
            continue
        try:
            text = path.read_text()
        except UnicodeDecodeError:
            continue  # binary file
        new = TEMPLATE_SECTION.sub("", text) if name == "README.md" else text
        for pattern, replacement in rules:
            new = pattern.sub(replacement, new)
        if name.endswith(".rst"):
            new = fit_rst_underlines(new)
        if new != text:
            path.write_text(new)
            changed += 1

    # Every file or folder whose name contains the package name, deepest first,
    # so a folder's contents move before the folder itself.
    to_rename: set[Path] = set()
    for name in git("ls-files", "-z").split("\0"):
        parts = Path(name).parts
        to_rename.update(
            Path(*parts[: i + 1]) for i, part in enumerate(parts) if OLD_PACKAGE in part
        )
    for old in sorted(to_rename, key=lambda p: -len(p.parts)):
        git("mv", str(old), str(old.parent / old.name.replace(OLD_PACKAGE, args.package)))

    # New names can make lines too long or change the order of #include lines,
    # so reformat with the pinned tools when `just install` has installed them.
    tools_installed = (REPO_ROOT / "python" / ".venv" / "bin" / "clang-format").exists()
    if tools_installed and shutil.which("just"):
        subprocess.run(["just", "cpp-format", "py-format"], cwd=REPO_ROOT, check=True)

    steps = ["Review the changes: git status && git diff"]
    if not (tools_installed and shutil.which("just")):
        steps.append(
            "Format the code with the new names: just install && just cpp-format py-format"
        )
    if not (args.author and args.email):
        steps.append(f"Set your name and email where {OLD_AUTHOR!r} remains: git grep {OLD_AUTHOR}")
    steps += [
        "Rebuild from scratch and check: just clean && just install && just check",
        "Commit.",
    ]
    print(f"Edited {changed} files and renamed {len(to_rename)} paths. Next:")
    for number, step in enumerate(steps, 1):
        print(f"  {number}. {step}")


if __name__ == "__main__":
    main()
