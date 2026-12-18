# Strata-Nova

Strata-Nova is a working area for trying new ideas on [Niko1221/Strata](https://github.com/Niko1221/Strata), the local LLM inference engine ("big AI models on any consumer hardware"). Changes are developed here first and sent as merge requests upstream once they are proven useful.

## Patches

### Skip missing experts (`STRATA_SKIP_MISSING_EXPERTS`)

When a MoE model's experts do not all fit on the GPU, a missing expert is normally copied over PCIe or computed on the CPU. This is slow and can stall decoding.

With `STRATA_SKIP_MISSING_EXPERTS` set to a non-zero value, a missed expert is dropped instead: neither copied over PCIe nor computed on the CPU. The GPU keeps only the experts it loaded at startup. The PCIe balance path is disabled when this is on.

Enable it with the environment variable:

```
STRATA_SKIP_MISSING_EXPERTS=1
```

Each skipped expert is logged to stderr. When the variable is unset, behavior is unchanged from upstream.

This works best on a 32GB GPU running Qwen3.8-Flash-Next: no visible drop in accuracy, but decoding is over 30% faster.

### Stop re-thinking filler (`STRATA_NO_RETHINK`)

While thinking, a model sometimes stalls on a filler that opens a new round of re-thinking:

```
... the select branch's binding doesn't leak outside. That means... or maybe the result
inside should work... no, actually the previous run failed with a validator error... Hmm,
```

and then loops in "Wait, / Actually, / Hmm," without ever getting to the answer.

With `STRATA_NO_RETHINK` set, the thinking is closed the moment one of these phrases opens a sentence **after real thinking** — the reply is cut there and the model is told to answer:

```
STRATA_NO_RETHINK="Wait,|Actually|Hmm,|Let me reconsider"
```

The variable holds the phrases, `|`-separated, for any model; unset or empty keeps the upstream behavior. A phrase counts only:

- at the start of a sentence (after `.`, `!`, `?` or a newline), never as the opening words ("Wait, let me think..." at the very start is a normal opening, not re-thinking),
- case-sensitive, and as a whole word (`Actually` matches, `Actualities` does not),
- at a clean point in the stream (no half-written tag or split character), exactly like the thinking budget does.

When it fires, the thinking is closed with the same wrap-up sentence the thinking budget uses — "I have thought about this long enough; time to give my answer." This reads as the model's own thought ending ("Hmm, ... I have thought about this long enough"), so the model accepts the close and answers normally. The server logs the cut:

```
[strata] re-thinking filler at 321 tokens: closing the thinking and answering
```

Tested on a local server: requests that used to loop in re-thinking now cut at the filler and return the correct answer; requests that think normally are untouched.

The same problem is attacked from the other side by [Swift-Qwen4-35B-A3B](https://huggingface.co/ukisai/Swift-Qwen4-35B-A3B), a fine-tune that gives a negative training score to the high-entropy tokens that start re-thinking loops, so the model learns never to emit them (~50% fewer thinking tokens). The result here is the same because the two methods only differ in where the loop dies: penalized in the loss function, or cut the moment it appears in the serving loop — either way the filler is gone, the thinking stops, and the answer comes out. This costs one environment variable, works on any model, and needs no training run or new weights.

## Original README

See [README_ORG.md](README_ORG.md) for the upstream Strata documentation.
