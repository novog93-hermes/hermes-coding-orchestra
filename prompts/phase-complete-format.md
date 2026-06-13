## Phase {N} Complete: {Phase Title}

{TL;DR — what was accomplished. 1-3 sentences.}

### Implementation Summary

{What was built and how}

### Files Created/Modified

- `path/to/file.py` — {what changed}

### Functions/Classes Created or Modified

- `function_name()` — {purpose}
- `ClassName` — {purpose}

### Tests

- `test_x()` — verifies {behavior}
- `test_y()` — verifies {behavior}

**Test Results**: {N} new tests, all passing. Full suite: {M} tests, {P} passed, 0 failed.

### RED → GREEN Log

```
RED:
$ pytest tests/test_x.py -v
FAILED test_x_behavior - AssertionError: ...

GREEN:
$ pytest tests/test_x.py -v
PASSED test_x_behavior
PASSED test_x_edge_case
```

### Review Status

**APPROVED** / **APPROVED with minor recommendations** / **NEEDS_REVISION** (fixed in {commit})

### Git Commit Message

```
type: short description (max 50 chars)

- Bullet 1
- Bullet 2
```
