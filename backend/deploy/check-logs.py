#!/usr/bin/env python3
"""Count suspicious log lines from one container. Never echo or save their contents."""

import re
import sys

# Keep matching byte-oriented so malformed UTF-8 cannot leak through decoding errors.
MARKER = re.compile(rb"""
    -----BEGIN[ A-Z]*PRIVATE[ ]KEY-----
    | \bpostgres(?:ql)?://[^:/\s]+:[^@\s]+@
    | \beyJ[\w-]+\.[\w-]+\.[\w-]+
    | \bFailing[ ]row[ ]contains[ ]\(
    | \bKey[ ]\([^)]+\)=\([^)]+\)
""", re.IGNORECASE | re.VERBOSE)

FIELD = re.compile(rb"""
    (?:
        \bBearer\s+
        | (?:^|[?&\s])(?:code|state)=
        | \$\d+\s*=\s*
        | \b(?:
            authorization|cookie|set-cookie|(?:x-)?api[_-]?key
            | (?:access|refresh|id|session)?[_-]?token
            | (?:[a-z]+[_-]){0,3}(?:password|(?:client[_-]?)?secret|private[_-]?key)
            | (?:code[_-]?)?verifier|nonce|flowId
            | (?:request|raw)?[_-]?body|payload|ciphertext|receipt
            | journal(?:[_-]?(?:entry|text))?|note|text|title|content
        )["']?\s*[:=]\s*
    )
    \[? ["']? (?:(?:Bearer|Basic)\s+)? (?P<value>[^\s"'&,}]+)
""", re.IGNORECASE | re.VERBOSE)

REDACTED = re.compile(rb"(?:redacted|\[?redacted\]|<redacted>|\*+|null|\$\d+)", re.IGNORECASE)


def suspicious(line):
    normalized = line.replace(rb'\"', b'"')
    if MARKER.search(normalized):
        return True
    return any(not REDACTED.fullmatch(m['value']) for m in FIELD.finditer(normalized))


if __name__ == '__main__':
    print(sum(1 for line in sys.stdin.buffer if suspicious(line)))
