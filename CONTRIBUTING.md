# Contributing

Thanks for helping. Bug reports, new workflows and support for more agents are all welcome.

## Setup

You need bash, `jq` and `git`. Go is optional and only used by the gate tests.

```sh
./tests/run.sh                                        # end-to-end tests
shellcheck --severity=warning install.sh kit/.agents/*.sh tests/run.sh
```

CI runs both on Ubuntu and macOS.

## Rules

- **Scripts must run on bash 3.2**, the macOS default. That means no associative arrays,
  `mapfile`, `${var,,}` or `readarray`, and no GNU-only flags (`sed -i` without a suffix,
  `readlink -f`).
- **Workflows and roles must stay tool-neutral.** They can't name a specific agent's tools or
  syntax. Anything tool-specific belongs in a generator in `kit/.agents/sync.sh`.
- **Each behaviour change gets a test** in `tests/run.sh`.
- **Keep prompts short.** Every line in a role or workflow should change what an agent does.

## Adding support for another agent

1. Add a `gen_<tool>` function to `kit/.agents/sync.sh`, emitting files through `emit`.
2. Add the tool's paths to `belongs_to_selected`, and the tool to the argument list and usage text.
3. Add tests, and a row to the table in the README.
4. Link the tool's documentation for the file formats in your pull request.

## Pull requests

Keep each pull request to one change, describe what you tested, and add a line to `CHANGELOG.md`
under **Unreleased**.
