# CLAUDE.md — Locale::Maketext::Utils

## What this is

Perl distribution extending `Locale::Maketext` with utilities for localization:
phrase normalization filters, output functions, caching, mock locales, and more.
Maintained by Daniel Muey, published on CPAN.

## Build and test

```bash
perl Makefile.PL
make
make test          # runs 18 test files via Test::Harness
prove -lv t/       # verbose, with lib path
prove -lv t/07.phrase_norm.t  # single file
```

Requires Perl 5.18+ (Locale::Maketext 1.23).

## Project layout

```
lib/Locale/Maketext/
  Utils.pm                  # Main class — extends Locale::Maketext
  Utils.pod                 # POD documentation for Utils.pm
  Utils/
    Mock.pm                 # On-the-fly mock locale objects
    MarkPhrase.pm           # translatable() string marker
    Phrase.pm               # Phrase parsing (bracket notation → struct)
    Phrase/
      cPanel.pm             # cPanel-specific normalization profile
      Norm.pm               # Normalization engine + result objects
      Norm/
        Ampersand.pm        # & vs &amp; checks
        BeginUpper.pm       # Sentence capitalization
        Compiles.pm         # Maketext compilation check
        Consider.pm         # Translatable-or-not heuristics
        Ellipsis.pm         # Ellipsis normalization (… vs ...)
        EndPunc.pm          # Trailing punctuation
        Escapes.pm          # Escape sequence validation
        Grapheme.pm         # Grapheme cluster checks
        Markup.pm           # HTML/markup in phrases
        NonBytesStr.pm      # Unicode notation detection
        WhiteSpace.pm       # Whitespace normalization
        _Stub.pm            # Template for new filters

t/
  00-16.*.t                 # Numbered test files (execution order matters)
  pod.t                     # POD validation
  lib/MyTestLocale.pm       # Test locale hierarchy (en, es, fr, pt_br)
```

## Key dependencies

- `Locale::Maketext` >= 1.23 (core)
- `Locales` >= 0.32 (CLDR data)
- `DateTime` (date/time localization)
- `Net::IDN::Encode` >= 2.005 (internationalized domain names)
- `Test::More`, `Test::Carp`, `Test::Warn`, `Test::NoWarnings` (test suite)

## Architecture notes

### Phrase normalization pipeline

`Phrase::Norm` is the core subsystem. It runs phrases through a chain of filters,
each producing warnings and/or violations. Two result types:

- `_Res` — aggregate result across all filters
- `_Res::Filter` — per-filter result

`Consider.pm` is special: it classifies phrases as translatable or not (e.g.,
`[asis,Whatever]` has nothing for translators to do).

### Bracket notation

Maketext uses `[func,arg1,arg2]` bracket notation. `Phrase.pm` parses this
into structured data via `phrase2struct()`. Key types: `text`, `var` (`[_1]`),
`func` (named functions like `numf`, `asis`, `output`).

### Output functions

`Utils.pm` provides ~30 `output_*` methods (output_chr, output_img, output_abbr,
etc.) that generate context-aware HTML/text. These are available as `[output,type,...]`
in bracket notation.

## Conventions

- POD uses `=encoding utf-8`, standard sections (NAME, SYNOPSIS, DESCRIPTION, INTERFACE)
- Methods documented with `=head2`
- Module versions: `$VERSION = 'X.XX'` at top of each `.pm`
- Error handling via `Carp` (croak/carp)
- Test files are numbered for execution order
- `t/07.phrase_norm.t` and `t/08.cpanel_norm.t` share structure (08 was cloned from 07)
- Test locale classes live in `t/lib/MyTestLocale.pm`

## Known quirks

- `Utils.pm` intentionally omits `use strict; use warnings;` (legacy design choice)
- `t/03.default_output_functions.t` may SIGSEGV on certain Perl/module combos
  (upstream `Net::IDN::Encode` XS issue on newer Perls)
- `META.json` is read by EUMM during `perl Makefile.PL` — stale copies cause
  confusing warnings. Regenerate with `make metafile` from a clean dist
- Smart quotes (Unicode curly quotes) appear in some filter replacement strings —
  editing these files requires care with tool encoding

## Testing tips

- Mock locale: `Locale::Maketext::Utils::Mock->new_mock('en')` for quick handles
- Filter tests use `run_32_tests()` helpers — follow the pattern in existing tests
- Environment vars: `$ENV{maketext_obj_skip_env}`, `$ENV{maketext_obj}` control
  some test behaviors
