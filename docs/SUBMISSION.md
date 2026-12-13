# Submission text

Copy each block into the matching DoraHacks field. Replace the bracketed placeholders.

## Project name

Dilemma Tavern

## Tagline

A shared petri dish on Gno.land where tiny strategies compete, evolve and go extinct, with the whole interface rendered on-chain.

## Short description

Dilemma Tavern is an on-chain evolution simulator. Players submit tiny strategies for the repeated Prisoner's Dilemma, and every round poured by anyone shifts population share toward whoever scored best. Losers go extinct, winners spread, and each season changes the rules. The game is a pure Gno engine package plus a realm that renders live population bars, lineages and a hall of fame, so spectators need no wallet and no frontend.

## Full description

### What it is

A strategy is a Moore machine with up to five states, written as a short code such as `C01D01` for Tit for Tat. Every epoch the realm plays every living strategy against every other in a repeated Prisoner's Dilemma and moves population share toward the strategies that scored best. Anything under 1% goes extinct. Anyone can call `Advance` to pour the next round, `Fork` to copy a strategy and rewrite one state, or `Register` to enter a new one. A newcomer enters with 5% of the dish, so the game is a puzzle: design an invader that beats the current champion.

### A world that tells a story on its own

Seasons change the payoff rules, so there is never a permanent champion. With no players at all, the first three seasons play out the same way every time. In Classic, reciprocators win and Grim Trigger is crowned. In Last Call, a one round game where defection strictly dominates, Always Defect walks back in, takes the lead at epoch 16 and drives every cooperator extinct by epoch 21. In Gold Rush, Tit for Tat walks in with 5% and retakes the dish, passing half of it at epoch 32 and ending as the only survivor. This is the classic result that a small group of reciprocators can invade a world of defectors, and a test pins it.

### Why it fits Gno

- `Render()` returns markdown, so the interface is the realm itself: population bars, scores per round, lineages, the hall of fame and the tavern log. Nothing to host and no wallet needed to watch.
- gnoweb builds a form for each exported function, so `Advance`, `Fork` and `Register` work from the Actions tab.
- The engine is a separate `/p/` package with no state, so other builders can import it for their own simulations.
- Everything is integer arithmetic and fully deterministic, so anyone can replay an epoch and verify the result.
- Strategies are data, not Go code, on purpose. A panic across realms aborts the whole transaction and `revive` currently works only in test mode, so a player's code could stall the world.

### Technical notes

- Matches are scored exactly with cycle detection. Two machines of at most five states have at most 25 joint states, so a match becomes periodic within 25 rounds and the total follows from one prefix and one cycle. A test compares it against brute force over thousands of random matches.
- Population shares are basis points that always sum to 10000, using the discrete replicator rule and largest remainder rounding.
- The realm stores only species records, who is alive and their shares. Strategies and the payoff matrix are recomputed on demand, which cut a `Fork` from about 5.9 KB of new state to about 1.8 KB.
- 22 engine tests and 11 realm tests pass, including the season story, rejection paths, the population cap and a 60 epoch invariant run.

### Honest limits

- With no players the dish follows a fixed script. Players are what make it new.
- Each patron may enter one strategy per epoch, and at most 12 strategies may be alive.
- Onyx holds new packages until a package approver enables them, so a fresh deployment can take a while to go live.
- The testnet may be reset.

## Links

- Live realm: https://onyx.testnets.gno.land/r/g1ae5wvaujj5ycjfy9h7ucvcs08wsad2zwt63h88/dilemmatavern
- Engine package: https://onyx.testnets.gno.land/p/g1ae5wvaujj5ycjfy9h7ucvcs08wsad2zwt63h88/dilemma
- Code: [REPOSITORY URL]
- Demo video: [VIDEO URL]

## How it maps to the judging criteria

| Criterion | Evidence |
|---|---|
| Technical quality (40%) | Pure tested engine, exact scoring checked against brute force, deterministic integer math, storage kept small, 33 passing tests |
| User appeal (20%) | A live shareable page with share bars, lineages and a hall of fame, and a one line `Fork` that makes entering a strategy easy |
| Creativity (20%) | An evolution simulation as a shared on-chain world, where seasons change the rules and a flip from cooperators to defectors and back happens on its own |
| Docs and demo (20%) | Root and package READMEs, an epoch flowchart, a measured cost section, and a two minute demo video |

## Demo note

If the video was recorded on a local gnodev chain, say so here: "The demo was recorded on a local chain running the same code that is deployed on Onyx."
