# SLSA Provenance Lab

Learn [SLSA v1.2](https://slsa.dev/spec/v1.2/onepage) **Build L0→L3** by doing normal release work: build, inventory, CI release, verify, harden, deploy-gate — not by running a list of mystery scripts.

**Open [`START_HERE.md`](START_HERE.md).**

| Doc | Use when |
|---|---|
| [`START_HERE.md`](START_HERE.md) | First login on the lab box |
| [`LAB_QUICKSTART.md`](LAB_QUICKSTART.md) | Full lab, shipping narrative (~80 min) |
| [`LAB_DETAILED.md`](LAB_DETAILED.md) | Same narrative with deeper command notes |

```
Linux box ──bootstrap──► you/my-slsa-lab (Actions)
                └──calls──► geet-we45/slsa-lab-builder@v1
```

There is **no Build L4**. A valid signature means **this builder produced it**, not **the code is safe**.
