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

## Original README

See [README_ORG.md](README_ORG.md) for the upstream Strata documentation.
