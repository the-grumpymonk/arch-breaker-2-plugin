# Arch Breaker 2 — Omarchy bar plugin

![Arch Breaker 2: Daily mode, live theme switching from the Omarchy theme picker, and vs CPU](https://raw.githubusercontent.com/the-grumpymonk/arch-breaker-2/main/docs/demo.gif)

The Arch Breaker 2 logo, sitting in your Omarchy bar.

- **Click** it to see today's Daily best and your Endless top 5, and start Daily, Endless, or Versus with one click.
- **Middle click** starts today's Daily straight away.
- In the panel: arrow keys + Enter, or press **D**, **E**, or **V**.

It follows your Omarchy theme and reads only the game's own save file. Nothing runs in the background, and nothing goes online unless you click **Install game**.

## Install

```sh
omarchy plugin add https://github.com/the-grumpymonk/arch-breaker-2-plugin.git --enable
```

Don't have the game yet? Click the icon and choose **Install game**. A terminal opens, installs pygame if needed (it may ask your password for that), and sets up Arch Breaker 2 v2.1.0 from https://github.com/the-grumpymonk/arch-breaker-2. No password is needed for the game itself.

To remove: `omarchy plugin remove rseaver06-ui.arch-breaker-2`

The plugin id stays `rseaver06-ui.arch-breaker-2` so existing Omarchy installs keep working after the GitHub account was renamed to the-grumpymonk.

## Feedback

Bugs and ideas: https://github.com/the-grumpymonk/arch-breaker-2/issues
Scores and chat: https://github.com/the-grumpymonk/arch-breaker-2/discussions

## Development

`node tests/model.test.js` checks the save-file reader.

After editing the QML, run `omarchy restart shell` to see the change (live reload did not pick up edits to this plugin, or new files in it).

MIT licensed.
