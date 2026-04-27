# CLAUDE.md — Locale::Maketext::Utils

## What this is

A Perl module extending `Locale::Maketext` with CLDR-aware localization utilities:
bracket notation (BN) phrase parsing, phrase normalization filters, output context
handling (HTML/ANSI/plain), datetime formatting, and byte formatting.

Author: Daniel Muey. CPAN distribution. License: Perl (Artistic/GPL).

## Build & test

```bash
perl Makefile.PL && make && make test
```

Single test file:

```bash
prove -v t/07.phrase_norm.t
```

Requires Perl 5.18+ (Locale::Maketext 1.23). Key deps: DateTime, Locales,
Net::IDN::Encode, Encode, Module::Want, Web::Detect, IO::Interactive::Tiny.

Test deps: Test::More, Test::Carp, Test::Warn, Test::NoWarnings.

## Project structure

```
lib/Locale/Maketext/Utils.pm          — Main module (1600+ lines): maketext overrides,
                                        output_* functions, quant/numf, datetime, is_future,
                                        format_bytes, context handling, singleton get_handle
lib/Locale/Maketext/Utils.pod         — Main POD documentation
lib/Locale/Maketext/Utils/Mock.pm     — Mock object for testing
lib/Locale/Maketext/Utils/MarkPhrase.pm — Exports translatable() marker function
lib/Locale/Maketext/Utils/Phrase.pm   — Bracket notation parser: phrase2struct(),
                                        type classification (var/basic/meth/complex),
                                        struct_is_entirely_bracket_notation()
lib/Locale/Maketext/Utils/Phrase/Norm.pm  — Normalization engine: runs filter chain,
                                             caches results, builds aggregate result
lib/Locale/Maketext/Utils/Phrase/Norm/    — Individual normalization filters:
    Ampersand.pm     — & handling and [output,amp] spacing
    BeginUpper.pm    — Phrase should start uppercase/BN/ellipsis
    Compiles.pm      — Validates phrase compiles as maketext
    Consider.pm      — Best practices: bare vars, hardcoded URLs, empty args
    Ellipsis.pm      — Ellipsis character and spacing normalization
    EndPunc.pm       — Trailing punctuation checks
    Escapes.pm       — Escape sequence detection
    Grapheme.pm      — Unicode grapheme cluster detection
    Markup.pm        — HTML markup character detection (<>"')
    NonBytesStr.pm   — Non-ASCII/unicode detection
    WhiteSpace.pm    — Whitespace normalization
    _Stub.pm         — Template for new filters
lib/Locale/Maketext/Utils/Phrase/cPanel.pm — cPanel-specific normalization config
lib/Locale/Maketext/Utils/Phrase/Core.pm   — (INCOMPLETE, DO NOT USE) Core phrases
```

## Testing conventions

- Tests are in `t/` numbered `00-16` (plus `pod.t`).
- `t/07.phrase_norm.t` and `t/08.cpanel_norm.t` are the normalization test suites
  (08 is a copy of 07 using cPanel config). Many PRs touch these files — merge
  order matters.
- `t/03.default_output_functions.t` has a known SIGSEGV from Net::IDN::Encode
  2.500 on Perl 5.42+ — upstream XS bug, not ours.
- Test::NoWarnings is used — unexpected warnings cause test failures.
- No `use strict`/`use warnings` in the main Utils.pm (commented out, works fine
  but not used in production). Filters DO use strict/warnings.

## Key patterns

- **Bracket notation (BN)**: `[method,arg1,arg2]` — the phrase templating syntax.
  Variables: `[_1]`, `[_2]`. Methods: `[quant,_1,file,files]`, `[output,strong,_1]`.
- **Phrase types**: `var` (`[_1]`), `basic` (`[asis,text]`), `basic_var` (`[numf,_1]`),
  `meth` (`[datetime,_1,date_format_full]`), `complex` (`[boolean,_1,yes,no]`).
- **Normalization result objects**: `_Res` (aggregate) and `_Res::Filter` (per-filter).
  Warnings and violations are tracked separately.
- **Output context**: `html`, `ansi`, `plain` — output functions adapt their rendering.

## Editing guidelines

- The Edit tool corrupts non-ASCII characters (Unicode smart quotes like \x{201c}).
  For files using these, use `perl -pi -e` for byte-level edits instead.
- Implicit returns are idiomatic Perl — the last expression in a sub IS the return
  value. Do not add explicit `return` unless changing behavior.
- Regex `/g` flag: check whether the code is inside a loop that handles items
  individually (common pattern in Consider.pm, Ellipsis.pm) before flagging as missing.
- The Ellipsis.pm medial placeholder save/restore logic with `while (m//g)` + `s///`
  is correct — Perl resets pos on string modification, making the loop re-scan.

## Commit style

Short imperative subjects. Examples from history:
```
rt144987: Update test regexps to account for non-ascii regular space
Warn when complex BN receives empty string as arg
phrase2struct() should keep empty string args
```

No conventional commits prefix required (though PRs may use them).
