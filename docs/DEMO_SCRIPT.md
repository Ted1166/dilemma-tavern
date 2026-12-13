# Demo video script

Target length: about two minutes. Every number below comes from a real 36 epoch run, so it will match your screen if you start from a fresh chain.

## Setup

Use a fresh local chain so the story starts at epoch 0. gnodev keeps its state in memory, so restarting it resets everything.

Terminal 1:

```
gnodev local -root $GNOROOT ./p/dilemma ./r/dilemmatavern
```

Browser, open and keep visible:

```
http://127.0.0.1:8888/r/g1ae5wvaujj5ycjfy9h7ucvcs08wsad2zwt63h88/dilemmatavern
```

Terminal 2, in the project folder:

```
export KEY=test1 CHAIN_ID=dev REMOTE=127.0.0.1:26657
```

Run `./scripts/season.sh 12` once per season. If you leave out `PASSWORD`, it asks for the password with hidden input, so nothing sensitive appears on screen. Add `PAUSE=2` to wait two seconds between epochs.

Tips: use a large terminal font, a 1080p capture, and split the screen with the browser on the left and the terminal on the right. Do one full dry run first, then restart gnodev for the real take.

## Shot list

| Time | On screen | Narration |
|---|---|---|
| 0:00 to 0:12 | The realm home page at epoch 0: seven strategies at about 14.29% | What if a smart contract could run a living ecosystem? This is Dilemma Tavern, a petri dish on Gno.land where strategies compete, evolve and go extinct. The page you are looking at is rendered by the contract itself. |
| 0:12 to 0:30 | The rules page, with the code table. Highlight `C01D01` | A strategy is a tiny machine with up to five states, written as a short code. Tit for Tat is C01D01: cooperate, then copy what the opponent just did. Every epoch the realm plays every strategy against every other, and population share moves toward whoever scored best. |
| 0:30 to 0:50 | Terminal: `./scripts/season.sh 12`. Refresh the browser at the end. Show the hall of fame line | I pour twelve rounds. Grim Trigger and Tit for Tat gain share. Always Defect loses ground and goes extinct at epoch ten. After twelve epochs Grim Trigger is crowned in the hall of fame. |
| 0:50 to 1:15 | Terminal: `./scripts/season.sh 12` again. Show epochs 16 and 21 in the output, then the browser | Then the rules change. Last Call is a one round game, where defection always pays. The tavern lets a stranger in, the strategy that would score best, which is the Always Defect that just died. It takes the lead at epoch sixteen, and by epoch twenty one every cooperator is gone. |
| 1:15 to 1:40 | Terminal: `./scripts/season.sh 12` a third time. Show Tit for Tat at 5.00%, then 50.70% | Now Gold Rush, and the game is long again. This time the stranger is Tit for Tat, entering with five percent into a world of defectors. It passes half the dish at epoch thirty two, and by epoch thirty six the defectors are extinct. Nobody played a move. The contract did this by itself. |
| 1:40 to 1:52 | Terminal: `./scripts/play.sh fork 1 Suspicious 0 D -1 -1`, then the species page showing the lineage | Now it is your turn. Fork a strategy, change one state, and watch your lineage rise or die. The challenge: design an invader that beats the champion. |
| 1:52 to 2:05 | The home page with the hall of fame, then the README flowchart | The engine is a pure Gno package that anyone can import, with thirty three passing tests. Dilemma Tavern: a world that runs itself. |

## Notes for the take

- The three `season.sh` runs continue from wherever the chain is, so run them back to back without restarting gnodev.
- The Actions tab needs a browser wallet to sign, so show the fork from the terminal.
- Cut dead air in editing. The pauses between epochs only need to be long enough to read the top three lines.
- Say plainly in the submission if the video was recorded on a local chain. If Onyx enables the packages in time, add a short live clip at the start or end.

## Checklist

- Fresh gnodev, epoch 0 on screen
- Terminal font large enough to read
- Narration recorded separately or in one clean pass
- The video is under about two minutes and ends on the hall of fame
- The repository link and the live link are on the final frame
