# Contributing to BagTriage

## Setup
    git clone https://github.com/Briancoughlin/BagTriage.git
    cd BagTriage
    py -3.11 -m pip install --target .deps -r tests/requirements.txt
    git config core.hooksPath .githooks

The last line runs the checks before every commit.

## Project structure
    BagTriage/      the addon (copy this into Interface\AddOns)
      Weights.lua    default and saved stat weights
      Evaluator.lua  what may be deleted, equipped or disenchanted
      Pawn.lua       reads Pawn strings
      Queue.lua      notices new gear; the Keep list
      Core.lua       the one deletion, and when to show a card
      UI.lua         the popup
      Settings.lua   the weights and kept items window
      Marks.lua      padlock and tooltip line
      Vendor.lua     warns when a kept item is sold
      Minimap.lua    minimap button
    probe/          a throwaway check of what the game offers; changes nothing
    tests/          tests and fake game APIs
    tools/          safety scan

## Making changes
1. Fork the repo and create a branch.
2. Write a test first, then the change.
3. Run the checks (see the README).
4. Open a pull request against `main`. `main` accepts changes only that way.

Try popup, window and combat changes in game too; the tests cannot see them. See
[docs/testing.md](docs/testing.md).

## Protected files
A pull request that edits `.github/`, `.githooks/` or `tools/` is flagged for a
closer look, because those files control the checks themselves.

## Reporting bugs
Open an issue with what you did, what happened, and any error text.
