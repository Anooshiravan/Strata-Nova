# Patch plan: cut Qwen4 re-thinking (`STRATA_QWEN4_NO_RETHINK`)

Qwen4's thinking often stalls on filler like "Wait,", "Actually,", "Hmm,",
"Let me reconsider" and keeps re-thinking. This patch stops the thinking there
and closes it, so the model answers sooner.

## Where

`terminal/serve/server.py`, the token loop in `run()` (~line 6805), where the
thinking (reasoning) text is produced.

## Detect

- Only for Qwen4 (`self.family == "qwen4"`).
- Watch the thinking text. When a sentence starts with one of (case-sensitive,
  capital first letter):
  - `Wait,`
  - `Actually,`
  - `Hmm,`
  - `Let me reconsider`
  - `Or`
  - `Alternatively`
  flag it.
- Confirmed against the live Qwen4 endpoint (`qwen4-35b-a3b-...` on GPU01).
  Dropped `Let me`/`Let's` and `Alternatively`: risk they legitimately open the
  thinking. Keep only the four above.
- Guard: only cut when real thinking already came before the marker (not at
  position 0). A filler at the very start is legitimate, not re-thinking.

## Stop and close

- Inject `REASONING_CLOSE` (`"\n\n\n"` — plain close, no filler), NOT the
  `REASONING_WRAP_UP` text ("I have thought about this long enough...").
- Then continue to the answer, same as the existing budget/wrap path.

## Gate

- Env var `STRATA_QWEN4_NO_RETHINK`. Off by default (unset = upstream
  behavior). Read once, like `STRATA_SKIP_MISSING_EXPERTS`.

## Open decisions

1. Cut at the marker, or also hide the marker text already streamed to the
   client?
2. Exact marker set / matching (sentence start only? case? punctuation?).
3. Confirm behavior against the live Qwen4 endpoint before committing.
