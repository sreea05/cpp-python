set shell := ["bash", "-euo", "pipefail", "-c"]

cpp_dir := "cpp"
py_dir := "python"
venv_bin := justfile_directory() / py_dir / ".venv" / "bin"
cmake_exe := venv_bin / "cmake"
ctest_exe := venv_bin / "ctest"

# List available recipes
default:
    @just --list

# ── Dependencies ──────────────────────────────────────────────────────────────

# Install the Python tools and C++ libraries (uses $VCPKG_ROOT/vcpkg)
install:
    cd {{ py_dir }} && uv sync --locked
    cd {{ cpp_dir }} && "${VCPKG_ROOT:?set VCPKG_ROOT to your vcpkg directory (see README)}/vcpkg" install --x-feature=tests
    uv run --project {{ py_dir }} pre-commit install

# ── Build and test ────────────────────────────────────────────────────────────

# Build the C++ library, tests and Python extension (preset: release, debug, asan or tsan)
cpp-build preset="release":
    cd {{ cpp_dir }} && "{{ cmake_exe }}" --preset {{ preset }}
    cd {{ cpp_dir }} && "{{ cmake_exe }}" --build --preset {{ preset }}

# Build and run the C++ tests (preset: release, debug, asan or tsan; kind: unit or integration)
cpp-test preset="release" kind="": (cpp-build preset)
    #!/usr/bin/env bash
    set -euo pipefail
    # The HTML report is written even when tests fail.
    cd {{ cpp_dir }}
    # Start the coverage counts (debug build only) from zero.
    find build/{{ preset }} -name '*.gcda' -delete
    results=build/{{ preset }}/test-results/{{ if kind == "" { "all" } else { kind } }}
    rm -f "$results.xml" "$results.html"
    status=0
    "{{ ctest_exe }}" --preset {{ preset }} \
        {{ if kind == "" { "" } else { "-L '^" + kind + "$'" } }} \
        --output-junit "$PWD/$results.xml" || status=$?
    if [[ -f "$results.xml" ]]; then
        "{{ venv_bin }}/python" "{{ justfile_directory() }}/tools/test_report.py" "$results.xml" "$results.html" \
            "C++ tests · {{ preset }} · {{ if kind == "" { "all" } else { kind } }}"
        echo "Test report: {{ cpp_dir }}/$results.html"
    fi
    exit "$status"

# Run the C++ tests (debug) with a coverage report (coverage must be 100%)
cpp-test-coverage: (cpp-test "debug")
    #!/usr/bin/env bash
    set -euo pipefail
    # The report is written even when coverage is below 100%.
    cd {{ cpp_dir }}
    # Delete the objects and coverage notes of deleted sources, which gcovr
    # would otherwise report as uncovered.
    "{{ venv_bin }}/ninja" -C build/debug -t cleandead >/dev/null
    find build/debug -name '*.gcno' | while read -r f; do [[ -f "${f%.gcno}.o" ]] || rm -f "$f"; done
    rm -rf coverage/html && mkdir -p coverage/html
    status=0
    "{{ venv_bin }}/gcovr" --config gcovr/gcovr.cfg --root . --filter 'lib/src/' --filter 'lib/inc/' \
        --exclude-unreachable-branches --exclude-throw-branches --decisions \
        --html-template-dir gcovr/templates \
        --print-summary --html-details coverage/html/index.html --txt \
        --fail-under-line 100 --fail-under-branch 100 --fail-under-decision 100 || status=$?
    echo "Coverage report: {{ cpp_dir }}/coverage/html/index.html"
    exit "$status"

# Build (release) and run the Python tests (kind: unit or integration)
py-test kind="": (cpp-build "release") (_pytest kind "false")

# Build (release) and run the Python tests with a coverage report (coverage must be 100%)
py-test-coverage: (cpp-build "release") (_pytest "" "true")

# Run pytest (kind: unit, integration or both; coverage: true or false). The
# HTML test report, and the coverage report, are written even when tests fail.
_pytest kind coverage:
    #!/usr/bin/env bash
    set -euo pipefail
    cd {{ py_dir }}
    results=test-results/{{ if kind == "" { "all" } else { kind } }}
    rm -f "$results.xml" "$results.html"
    {{ if coverage == "true" { "rm -rf coverage/html" } else { "" } }}
    status=0
    uv run pytest {{ if kind == "" { "tests/unit/ tests/integration/" } else { "tests/" + kind + "/" } }} -v \
        {{ if coverage == "true" { "--cov=core_lib --cov-branch --cov-report=term-missing --cov-report=html:coverage/html --cov-fail-under=100" } else { "" } }} \
        -o junit_logging=all --junitxml="$results.xml" || status=$?
    if [[ -f "$results.xml" ]]; then
        "{{ venv_bin }}/python" "{{ justfile_directory() }}/tools/test_report.py" "$results.xml" "$results.html" \
            "Python tests · {{ if kind == "" { "all" } else { kind } }}"
        echo "Test report: {{ py_dir }}/$results.html"
    fi
    if [[ {{ coverage }} == true && -f coverage/html/index.html ]]; then
        echo "Coverage report: {{ py_dir }}/coverage/html/index.html"
    fi
    exit "$status"

# ── Packages ──────────────────────────────────────────────────────────────────

# Build the C++ package zip for other CMake projects, and check it works
cpp-package:
    #!/usr/bin/env bash
    set -euo pipefail
    cd {{ cpp_dir }}
    # Build the library alone in Release and Debug, then zip both with CPack
    # (see cpp/cmake/Packaging.cmake).
    rm -rf dist
    "{{ cmake_exe }}" --preset package
    "{{ cmake_exe }}" --build build/package --config Release
    "{{ cmake_exe }}" --build build/package --config Debug
    "{{ venv_bin }}/cpack" --config build/package/CPackConfig.cmake -C "Release;Debug"

    # Check: build cpp/test_package against the unzipped package, in both.
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    "{{ cmake_exe }}" -E chdir "$tmp" "{{ cmake_exe }}" -E tar xf "$PWD"/dist/*.zip
    triplet=$(sed -n 's/^VCPKG_TARGET_TRIPLET:STRING=//p' build/package/CMakeCache.txt)
    "{{ cmake_exe }}" -S test_package -B "$tmp/build" -G "Ninja Multi-Config" \
        -DCMAKE_MAKE_PROGRAM="{{ venv_bin }}/ninja" \
        -DCMAKE_PREFIX_PATH="$(echo "$tmp"/core_lib-*);$PWD/vcpkg_installed/$triplet"
    for config in Release Debug; do
        "{{ cmake_exe }}" --build "$tmp/build" --config "$config"
        "$tmp/build/$config/test_package"
    done
    echo "C++ package: {{ cpp_dir }}/$(ls dist/*.zip)"

# ── Python package ───────────────────────────────────────────────────────────

# Build a Python wheel for this machine.
#
# --no-build-isolation builds with python/.venv, so uv.lock pins the build
# tools, as it does for the tests.
#
# The wheel works with the venv's Python version, on Linux systems at least as
# new as this one. For portable (manylinux) wheels, run cibuildwheel from the
# repository root (needs Docker; configured in python/pyproject.toml; last used
# with version 4.3.5):
#     uvx cibuildwheel python
py-package:
    rm -rf {{ py_dir }}/dist
    cd {{ py_dir }} && uv build --wheel --no-build-isolation --python .venv/bin/python

# ── Lint / Format ─────────────────────────────────────────────────────────────

# Check python/uv.lock matches python/pyproject.toml
py-lock-check:
    cd {{ py_dir }} && uv lock --check

# Format Python code and sort imports (ruff)
py-format:
    cd {{ py_dir }} && uv run ruff check --select I --fix src/ tests/ ../tools/ ../cpp/gdb/
    cd {{ py_dir }} && uv run ruff format src/ tests/ ../tools/ ../cpp/gdb/

# Check Python formatting and import order (ruff)
py-format-check:
    cd {{ py_dir }} && uv run ruff format --check src/ tests/ ../tools/ ../cpp/gdb/
    cd {{ py_dir }} && uv run ruff check --select I src/ tests/ ../tools/ ../cpp/gdb/

# Fix Python lint issues (ruff)
py-lint-fix:
    cd {{ py_dir }} && uv run ruff check --fix src/ tests/ ../tools/ ../cpp/gdb/

# Check Python linting (ruff)
py-lint-check:
    cd {{ py_dir }} && uv run ruff check src/ tests/ ../tools/ ../cpp/gdb/

# Check the Python types (mypy)
py-type-check:
    cd {{ py_dir }} && uv run mypy src/ tests/ ../tools/

# Format C++ code (clang-format)
cpp-format:
    "{{ venv_bin }}/clang-format" -i -style=file:{{ cpp_dir }}/.clang-format \
        $(git ls-files '{{ cpp_dir }}/*.cpp' '{{ cpp_dir }}/*.hpp')

# Check C++ formatting (clang-format)
cpp-format-check:
    "{{ venv_bin }}/clang-format" --dry-run --Werror -style=file:{{ cpp_dir }}/.clang-format \
        $(git ls-files '{{ cpp_dir }}/*.cpp' '{{ cpp_dir }}/*.hpp')

# Check the committed type stubs match the bindings
py-stubs-check: (cpp-build "release")
    #!/usr/bin/env bash
    set -euo pipefail
    # Every C++ build regenerates the stubs, so they are out of date exactly
    # when the build left them different from git.
    changes=$(git status --porcelain -- {{ py_dir }}/src/core_lib/_core)
    if [[ -n "$changes" ]]; then
        echo "$changes"
        git diff -- {{ py_dir }}/src/core_lib/_core
        echo "Stubs are out of date: the build regenerated them; commit the changes above"
        exit 1
    fi

# Check the C++ code (clang-tidy)
cpp-tidy: (cpp-build "release")
    cd {{ cpp_dir }} && "{{ venv_bin }}/clang-tidy" -p build/release --quiet $(git ls-files '*.cpp' ':!:test_package/*')

# ── Documentation ────────────────────────────────────────────────────────────

# Generate C++ API documentation (Doxygen + Sphinx/Breathe)
cpp-docs:
    cd {{ cpp_dir }} && doxygen docs/Doxyfile
    cd {{ cpp_dir }} && "{{ venv_bin }}/sphinx-build" -b html docs docs/sphinx

# Generate Python documentation (Sphinx)
py-docs:
    cd {{ py_dir }} && uv run sphinx-build -b html docs docs/_build

# ── Clean ─────────────────────────────────────────────────────────────────────

# Remove all artifacts
clean:
    git clean -Xdf
