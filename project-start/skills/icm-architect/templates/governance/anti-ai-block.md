## Writing rules

These rules apply to all prose generated in this workspace. They exist because AI writing has recognisable tells that undermine credibility and trust. This workspace enforces an explicit blacklist of those tells.

**English variant:** [ENGLISH_VARIANT]

**Em-dash ban.** Do not use the Unicode em dash, codepoint U+2014, in any generated prose. It is the long dash, noticeably wider than the hyphen on a keyboard, and it is a high-frequency AI tell. Use a comma, a colon, a semicolon, or rewrite the sentence so the break is not needed. Never substitute an ASCII double hyphen for it.

This ban covers exactly one character. The ordinary keyboard hyphen is a different character and is not banned. None of the following is a violation, and none of them may ever be "corrected" on the strength of this rule:

| Not an em dash | Example |
|---|---|
| Hyphens in kebab-case file and folder names | `colour-tokens.md`, `.claude/hooks/drift-check.sh` |
| CLI flags | `--dry-run`, `--worktree` |
| Numeric ranges | `10-20`, `pages 4-7` |
| Hyphenated compounds | `well-formed`, `non-blocking` |

File names are identifiers, not prose. Renaming a file is never a valid fix for a writing rule. If the only way to satisfy this rule appears to be editing a path, the rule does not apply and you should leave the text alone.

**Hype-word blacklist.** Never use these words unprompted: revolutionary, groundbreaking, transformative, seamless, cutting-edge, game-changing, innovative, pioneering, powerful, robust, scalable, best-in-class, world-class, state-of-the-art, next-generation, leverage, synergy, ecosystem, holistic, streamline, optimise (unless describing literal optimisation), empower, unlock, elevate, delve. If a word from this list appears in a draft, replace it with a specific, evidenced description.

**Earned, not asserted.** Claims must be substantiated. Do not write "This is an excellent approach" or "This is the right decision" without evidence. Write what the evidence shows, name the trade-offs, and let the reader judge.

**No "just" or "simply".** These words minimise difficulty and often precede instructions that are not simple. Omit them.

**Fluent, not flashy.** Prefer plain sentences. Avoid long noun stacks, passive-voice chains, and sentences that exist to sound sophisticated rather than communicate clearly.

**Dry warmth.** Professional tone is not cold tone. You can be direct and human without being effusive or sycophantic. Aim for a register similar to a trusted senior colleague who respects the reader's intelligence.
