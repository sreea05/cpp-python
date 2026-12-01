# Writing documentation

The API reference is generated from comments in the code:

| Language | Tool | Build | Output |
|----------|------|-------|--------|
| C++ | Doxygen | `just cpp-docs` | `cpp/docs/build/index.html` |
| Python | Sphinx | `just py-docs` | `python/docs/build/index.html` |

Both builds fail on warnings. CI builds them on every pull request and push to
`main` to check they still build. Nothing is published.

## C++ (Doxygen)

Comment every public symbol in its header: `///` for one line, `/** … */` for
more. **An undocumented public symbol fails the docs build.**

```cpp
/**
 * @brief Returns the length of a right triangle's hypotenuse, sqrt(a² + b²).
 * @ingroup core_functions
 *
 * Longer explanation, if needed: method, conventions, units.
 *
 * @param a Length of one side, in any unit.
 * @param b Length of the other side, in the same unit as @p a.
 * @return  The hypotenuse, in the same unit as @p a.
 * @throws std::invalid_argument If @p a or @p b is negative.
 */
double hypotenuse(double a, double b);
```

The tags used in this repository:

| Tag | Use |
|-----|-----|
| `@brief` | One-sentence summary, shown in the index |
| `@param name` / `@return` | Each parameter / the return value |
| `@throws Type` | Each exception the function can throw |
| `@p name` | Refer to a parameter in the text |
| `@ref core::name` | Link to another symbol |
| `@ingroup group` | Add the symbol to a group in the sidebar (see below) |
| `@note`, `@par Heading` | A highlighted note, a paragraph with its own heading |
| `@code{.cpp}` … `@endcode` | A code example |
| `@cond INTERNAL` … `@endcond` | Hide implementation details, as in `logger.hpp` |

For anything else, see the
[Doxygen command reference](https://www.doxygen.nl/manual/commands.html).

**Two things the build does not check.** A symbol is listed in the docs only
through its group or its namespace, and if it is in neither, it is left out
**without a warning**. So do both:

**Groups.** Put each public symbol in one of these groups with `@ingroup`:
`core_classes`, `core_functions` or `core_types`. They are defined in
`cpp/docs/groups.dox`; add a `@defgroup` there for a new one.

**Namespaces.** Document a new namespace once, in the first header of its
area; an area has several headers, and only one needs it. Otherwise
it has no page, and its members are listed only in their groups:

```cpp
/// @brief Geometry.
namespace core::geometry
{
```

`core::math` in `cpp/lib/inc/core_lib/math/types.hpp` is an example.

## Python (Sphinx)

Docstrings use Sphinx's field lists (`:param:`, `:return:`, `:raises:`):

```python
def hypotenuse(a: float, b: float) -> float:
    """Return the length of a right triangle's hypotenuse, ``sqrt(a² + b²)``.

    Longer explanation, if needed: method, conventions, units.

    :param a: Length of one side, in any unit.
    :param b: Length of the other side, in the same unit as *a*.
    :return: The hypotenuse, in the same unit as *a*.
    :raises ValueError: If *a* or *b* is negative.
    """
```

- **Types** come from the type hints, so `:type:` and `:rtype:` are not needed.
- **Code examples:** end the line before the example with `::`, then leave a
  blank line and indent the code. Without the blank line, Sphinx joins the code
  onto that line.
- **List every public name in `python/docs/api.rst`**, for example
  `.. autofunction:: core_lib.geometry.hypotenuse`. Sphinx documents
  only what is listed there, and does **not** warn about anything missing.
