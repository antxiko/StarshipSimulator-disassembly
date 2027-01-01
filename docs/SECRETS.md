# Secrets

## Twenty-two doors that lead nowhere

All over the program there are calls to **page C000h of memory**, and the first thing the game does is fill all of it with the same instruction: *return*. They are 22 key points, such as when you are hit, when you destroy someone or when a fight begins, and at every one it goes there and comes back without doing anything.

They allow something to be hooked in there without touching the cartridge. Whether that was for testing the game while it was being made or for expanding it later, nothing says.

## Keys the screen does not mention

- **DEL** starts again without losing the high score.
- **F4** pools all the energy and shares it out evenly. In exchange, the beam and the jump stop working for a while.
- **Space** fires both weapons at once: every time you use it, a torpedo is spent.

## Enemies that arrive damaged

When a fight begins, the game often breaks **the gun on one side of the enemy ship**. That is the computer's *t*: if you see it, it cannot fire at you from there. Six times out of ten there is one like that.

## Left over

Five routines nothing calls, one of them for ten beeps, and the explosion mentioned above.
