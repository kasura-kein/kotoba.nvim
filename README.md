# kotoba.nvim

A Neovim 0.12+ plugin for Japanese learners that integrates `dictd` for instant offline dictionary lookups and optional `fcitx5` auto-switch support.

![dictionary preview window](img/dict_preview.png)

## Features

- **Instant Dictionary Lookups:** Query local `dictd` dictionaries directly from Neovim.
- **Optional `fcitx5` Integration:** Automatically switch or toggle `fcitx5` input methods when entering/exiting Insert mode.

## Requirements

- **Neovim 0.12+**
- **`dictd` and `dict` CLI** installed and running locally with at least one dictionary database configured.
- **`fcitx5` (`fcitx5-remote`)** *(Optional)* — Required only if you enable automatic IME switching.

## Installation

Using Neovim 0.12+'s built-in `vim.pack`:

```lua
vim.pack.add({
  { src = "https://github.com/kasura-kein/kotoba.nvim" },
  -- optional but recomended for better japanese word segmenter
  { src = "https://github.com/sirasagi62/tinysegmenter.nvim.git" },
})

require("kotoba").setup()
```

## Configuration

Here is the default configuration. Pass a table to `setup()` to override any option:

```lua
require("kotoba").setup({
  dictd = {
    tinysegments = true,    -- use tinysegments if it's installed
    default_dict = nil,     -- default lookup dictionary
    hightlight = true,      -- hightlight search text
    -- floating window appearance
    preview = {
      border = 'rounded',
      focus_id = 'KBLookup',
      max_width = 80,
      max_height = 25,
      focus = true,         -- auto focus preview window
    },
    keymaps = {
      search = nil,         -- search word under cursor / region
      close = '<leader>q',  -- close preview
    },
  },
  ime = {
    -- auto deactivate IME when returning to normal mode
    auto_switch = true,
    -- keep ime off if it was manually switched on insert mode
    keep_insert_state = true,
  },
})
```

## Usage

### Commands

| Command | Description |
| :--- | :--- |
| `:KBDict [word] [dict=<name>]` | Look up `{word}` using `dictd`. If `{word}` is omitted, looks up the word under the cursor. To set a specific dictionary pass `{dict=<name>}` or leave `{dict=}` empty to bypass *`default_dict`* config. |

## Troubleshooting

- **`dict: command not found` or empty results:** Ensure the `dictd` daemon is running (`systemctl status dictd`) and test your setup in the terminal with `dict 食べる`.
- **`fcitx5` features not working:** Verify `fcitx5-remote` is available in your `$PATH` and set *`ime.auto_switch = true`* in your `setup()` options.

## License

MIT

