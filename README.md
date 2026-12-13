# Dilemma Tavern

A shared petri dish on Gno.land where tiny strategies for the repeated Prisoner's Dilemma compete and evolve. Strategies are data, not code. Every epoch the realm plays every living strategy against every other, then moves population share toward whoever scored best. Losers go extinct, winners spread, and anyone can invade with a mutation of their own. Anyone can pour the next round by calling `Advance`.

The whole interface is the realm's own `Render` output, so spectators need no wallet and no frontend.

## Layout

```
p/dilemma           pure engine package, importable by other builders
r/dilemmatavern     the realm: state, entry points, Render pages
scripts/            setup, deploy and play helpers
```

## How it works

A strategy is a Moore machine with one to five states. Each state takes three characters: the action (`C` or `D`), the next state if the opponent cooperated, and the next state if the opponent defected. State 0 is the start.

| Strategy | Code |
|---|---|
| Always Defect | `D00` |
| Always Cooperate | `C00` |
| Tit for Tat | `C01D01` |
| Grim Trigger | `C01D11` |
| Pavlov | `C01D10` |
| Tit for Two Tats | `C01C02D02` |
| Alternator | `C11D00` |

Matches are scored exactly with cycle detection. Two machines with at most five states each have at most 25 joint states, so a match becomes periodic within 25 rounds and the full payoff follows from one prefix and one cycle. The engine never loops for the full round count.

Population shares are integers in basis points that always sum to 10000. A step applies the discrete replicator rule, drops anything under 1%, and renormalizes with the largest remainder method, so results are deterministic and anyone can replay an epoch.

Rules:

- At most 12 strategies live at once. A newcomer evicts the lowest share.
- A newcomer enters with 5% of the dish, taken proportionally from everyone else.
- Each patron may enter one strategy per epoch, and at most 12 strategies may enter per epoch.
- An epoch can be poured once 10 blocks have passed since the last one. The caller is credited as barkeep.
- Every 12 epochs the season ends, the leader is recorded in the hall of fame, and the payoff rules rotate through Classic, Last Call, Gold Rush and Mercy.
- At the start of each new season a stranger walks in: the classic strategy not currently in the dish that would score best against it, entering with 5%.

## The story the dish tells

With no players at all, the first three seasons play out the same way every time. In Classic, reciprocators win and Grim Trigger is crowned. Last Call is a one round game where defection strictly dominates, so Always Defect arrives, takes the lead at epoch 16 and drives every cooperator extinct by epoch 21. In Gold Rush, Tit for Tat walks in at 5%, grows to half the dish by epoch 32, and wipes out the defectors by epoch 36. This is pinned by a test. Players then change the story by entering strategies of their own.

## An epoch at a glance

![One epoch in Dilemma Tavern](docs/epoch-loop.svg)

## Entry points

```
Advance()
Fork(parentID, name, state, action, nextOnC, nextOnD)
Register(name, code)
```

`Fork` copies a strategy and rewrites one state. Pass an empty action to keep the parent's action, and -1 for either next state to keep the parent's value. `Register` takes a full code string.

Render paths: the home page, `rules`, `hall`, and `species/<id>`.

## Engine API

`p/dilemma` exposes `Parse`, `Encode`, `Mutate`, `Play`, `Matrix`, `Extend`, `DropRow`, `Replicate`, `Prune`, `Seed`, `Without`, `Fitness`, `Evenly`, `Leader`, the `Params` and `Season` types, and formatting helpers. It holds no state and can be imported by any realm.

## Develop

Requires the `gno` toolchain. The workspace file at the root lets the realm resolve the local engine package.

```
gno test ./p/dilemma -v
gno test ./r/dilemmatavern -v
gno lint ./p/dilemma ./r/dilemmatavern
gnodev ./p/dilemma ./r/dilemmatavern
```

## Watch the story locally

With gnodev running and the `test1` key imported, this pours epochs for you, burning cheap blocks as needed to get past the cooldown, and prints the top three strategies after each one. It refuses to run on any chain other than `dev`.

```
export KEY=test1
PASSWORD=yourpassword ./scripts/season.sh 36
```

Pass a different epoch count as the first argument, and set `PAUSE=2` to wait two seconds between epochs, which is useful for screen recording. Keep the realm page open in a browser and refresh it as the run goes. 36 epochs take about 75 seconds.

## Deploy

The code ships with a placeholder namespace. Set yours, which is either your g1 address or a name you have registered:

```
./scripts/setup.sh g1youraddress
```

Then deploy. Take the chain id and RPC endpoint from https://docs.gno.land/resources/gnoland-networks, because testnets are replaced regularly:

```
export KEY=mykey CHAIN_ID=<chain-id> REMOTE=<rpc-url>
./scripts/deploy.sh
./scripts/play.sh render
./scripts/play.sh advance
./scripts/play.sh fork 1 Suspicious 0 D -1 -1
./scripts/play.sh register "My Strategy" C01D10
```

Onyx parks every new package until a package approver enables it, and until then the page shows "Not Yet Enabled" and calls fail. Approval is usually automatic and has taken from a minute to some hours. Check progress with `./scripts/status.sh`, or run `WATCH=1 ./scripts/status.sh` to poll every 30 seconds until both packages are live. Deployed paths are immutable, so do not redeploy while waiting. If a package is rejected, publish a new version under a new path.

Set `GNOKEY_FLAGS=-insecure-password-stdin` for non-interactive use. The gas fee is computed from the chain's current gas price with 50% headroom, because the network requires fee divided by gas wanted to reach the price floor. Set `GAS_FEE` to override it, or `SIMULATE=1` to estimate a call without sending it. Defaults are 100000000 gas for deployment, 40000000 gas per call, and a 300000000ugnot storage deposit limit for deployment.

## Verified so far

- 22 engine tests pass, including a comparison of cycle detection against brute force over thousands of random matches, the textbook payoffs for Tit for Tat, Grim Trigger, Pavlov and Tit for Two Tats against Always Defect, and both halves of the invasion story.
- 11 realm tests pass, covering cooldown, rate limit, rejection paths, the population cap, season rollover, a 60 epoch invariant run, every Render page, and the three season story with its champions.
- A full session was run against a local gnodev chain: render, Advance, Fork, lineage and species pages, and the computed gas fee.
- The setup script was run on a copy and the tests passed under the new namespace.

Not yet done: deployment to a public testnet.

## Measured costs on a local chain

- `Advance`: about 9.4M gas, and up to 12.4M at a season end where a stranger arrives. About 0.084 GNOT in total, of which the storage deposit is 0.009 GNOT in a typical epoch.
- `Fork`: about 7.1M gas and 0.24 GNOT in total, of which 0.18 GNOT is the storage deposit for about 1.8 KB of new state.

The realm stores only species records, the living list and their shares. Strategies and the payoff matrix are recomputed from the species codes whenever they are needed, which keeps storage small and lowers the gas that every call pays to load state.




<!-- adams@DESKTOP-8NPR7JN:~/hack/dilemma-tavern$ gnokey add -recover test1
Enter your bip39 mnemonic
source bonus chronic canvas draft south burst lottery vacant surface solve popular case indicate oppose farm nothing bullet exhibit title speed wink action roast
Enter a passphrase to encrypt your private key on disk: 
Repeat the passphrase: 

* test1 (local) - addr: g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5 pub: gpub1pgfj7ard9eg82cjtv4u4xetrwqer2dntxyfzxz3pq0skzdkmzu0r9h6gny6eg8c9dc303xrrudee6z4he4y7cs5rnjwmyf40yaj, path: <nil>
adams@DESKTOP-8NPR7JN:~/hack/dilemma-tavern$ -->

<!-- mykey (local) - addr: g1ae5wvaujj5ycjfy9h7ucvcs08wsad2zwt63h88 pub: gpub1pgfj7ard9eg82cjtv4u4xetrwqer2dntxyfzxz3pqt69rmzxr5s7l96n5rql5cy5ph87tgujjky6j8ql260f6a64kk42qu2ksza, path: <nil> -->