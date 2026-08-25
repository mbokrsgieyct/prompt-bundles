# prompt-bundles

A small bash prompt bundle for people who are still learning how shell prompts fit together. The prompt reads a JSON file, asks for the current git branch, and shows the last command's exit status before each new prompt.

## What it does

- Loads from `~/.config/prompt-bundles/prompt.json`.
- Adds a `PROMPT_COMMAND` hook in `.bashrc`.
- Shows `ok` for a clean exit and `err<code>` for a failure.
- Shows `git:<branch>` inside a repository.
- Shortens long branch names with a `...` prefix.
- Leaves the prompt unchanged when `git` is unavailable.

## Files

- `prompt.sh` - prompt functions and segment assembly.
- `.bashrc` - sources the prompt and installs the hook.
- `config/prompt.json` - separators, labels, and branch length.
- `tests/prompt_test.sh` - small checks for segments and trimming.

## Quick start

```sh
git clone https://github.com/mbokrsgieyct/prompt-bundles.git
cd prompt-bundles
cp -R .bashrc prompt.sh config ~/.config/prompt-bundles/
```

Then open a new shell and run `source ~/.bashrc`.

## Configuration

Edit `config/prompt.json` and keep the keys flat. `show_git` and `show_exit` accept `true` or `false`. `max_branch_length` must be a positive number.

## Caveats

- The parser expects one simple key per line in the JSON file.
- Only bash is tested; other shells need their own hook.
- Branch lookup runs on every prompt, so very large repositories can feel slower.

## Tests

```sh
bash tests/prompt_test.sh
```
